import 'dart:convert';

import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter/widgets.dart' show AppLifecycleListener, Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../onboarding/onboarding_state.dart';

/// The current time. Overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// A calendar day with no time, in local time.
DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// Days since 1970 of a calendar day: what turns daily texts (HomeWidgets.kt
/// counts the same way).
int dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

// ---------------------------------------------------------------------------
// Prayer times
// ---------------------------------------------------------------------------

typedef PrayerLocation = ({double lat, double lng});

/// Reads the phone's position once, after asking for permission.
/// Returns null if the person declines or location is off.
class LocationReader {
  const LocationReader();

  /// [ask]: ask for the permission if it isn't given yet. A refresh never
  /// asks; it only reads when the person already allowed it.
  Future<PrayerLocation?> read({bool ask = true}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && ask) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
      return (lat: p.latitude, lng: p.longitude);
    } on Exception {
      return null;
    }
  }
}

final locationReaderProvider = Provider<LocationReader>(
  (ref) => const LocationReader(),
);

/// Where prayer times are calculated for. Saved on the phone only.
class PrayerLocationNotifier extends Notifier<PrayerLocation?> {
  static const storageKey = 'home.location';

  @override
  PrayerLocation? build() {
    // Prayer times follow the phone: the location is read again when Home
    // opens and whenever the app comes back to the front.
    final listener = AppLifecycleListener(onResume: refresh);
    ref.onDispose(listener.dispose);
    Future.microtask(refresh);
    final raw = ref.read(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
      );
    } on Object {
      return null;
    }
  }

  /// Reads the latest location without asking, once one has been set.
  Future<void> refresh() async {
    if (!ref.mounted || state == null) return;
    final p = await ref.read(locationReaderProvider).read(ask: false);
    if (p == null || !ref.mounted) return;
    // Within about 1 km the times are the same: no change.
    final s = state;
    if (s != null &&
        (s.lat - p.lat).abs() < 0.01 &&
        (s.lng - p.lng).abs() < 0.01) {
      return;
    }
    await _save(p);
  }

  Future<void> _save(PrayerLocation p) async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode({'lat': p.lat, 'lng': p.lng}));
    state = p;
  }

  Future<bool> locate() async {
    final p = await ref.read(locationReaderProvider).read();
    if (p == null) return false;
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode({'lat': p.lat, 'lng': p.lng}));
    state = p;
    return true;
  }
}

final prayerLocationProvider =
    NotifierProvider<PrayerLocationNotifier, PrayerLocation?>(
      PrayerLocationNotifier.new,
    );

/// The city of a location, from the phone's own geocoder (Android
/// Geocoder, Apple CLGeocoder). Null when it has none or is offline.
class CityLookup {
  const CityLookup();

  Future<String?> city(PrayerLocation p) async {
    try {
      final marks = await Geocoding(locale: const Locale('en'))
          .placemarkFromCoordinates(p.lat, p.lng);
      for (final m in marks) {
        for (final name in [m.locality, m.subAdministrativeArea]) {
          if (name != null && name.trim().isNotEmpty) return name.trim();
        }
      }
    } on Object {
      // No geocoder, no network or no result: no city shown.
    }
    return null;
  }
}

final cityLookupProvider = Provider<CityLookup>((ref) => const CityLookup());

/// The city prayer times are for (Lagos, Liverpool…), beside "Next prayer".
/// Saved with the location it belongs to, so it is looked up once per move.
class PrayerCityNotifier extends Notifier<String?> {
  static const storageKey = 'home.city';

  @override
  String? build() {
    final where = ref.watch(prayerLocationProvider);
    if (where == null) return null;
    final prefs = ref.read(sharedPreferencesProvider);
    try {
      final j = jsonDecode(prefs.getString(storageKey) ?? '{}') as Map;
      if (j['name'] case final String name
          when _near(j['lat'], where.lat) && _near(j['lng'], where.lng)) {
        return name;
      }
    } on Object {
      // Unreadable: look it up again.
    }
    Future.microtask(() async {
      final name = await ref.read(cityLookupProvider).city(where);
      if (name == null || !ref.mounted) return;
      if (ref.read(prayerLocationProvider) != where) return;
      await prefs.setString(
        storageKey,
        jsonEncode({'lat': where.lat, 'lng': where.lng, 'name': name}),
      );
      state = name;
    });
    return null;
  }

  static bool _near(Object? saved, double now) =>
      saved is num && (saved - now).abs() < 0.01;
}

final prayerCityProvider = NotifierProvider<PrayerCityNotifier, String?>(
  PrayerCityNotifier.new,
);

/// Today's five prayers and which one is next.
class PrayerDay {
  PrayerDay._(this.times, this.next, this.nextAt);

  /// Calculated on the phone (Muslim World League, Shafi Asr).
  factory PrayerDay.at(PrayerLocation where, DateTime now) {
    final coords = adhan.Coordinates(where.lat, where.lng);
    final params = adhan.CalculationMethod.muslim_world_league.getParameters();
    adhan.PrayerTimes on(DateTime d) => adhan.PrayerTimes(
      coords,
      adhan.DateComponents(d.year, d.month, d.day),
      params,
    );
    final today = on(now);
    final times = {
      Prayer.fajr: today.fajr,
      Prayer.dhuhr: today.dhuhr,
      Prayer.asr: today.asr,
      Prayer.maghrib: today.maghrib,
      Prayer.isha: today.isha,
    };
    for (final p in Prayer.values) {
      if (times[p]!.isAfter(now)) return PrayerDay._(times, p, times[p]!);
    }
    // After Isha: tomorrow's Fajr is next.
    final tomorrow = on(dayOf(now).add(const Duration(days: 1)));
    return PrayerDay._(times, Prayer.fajr, tomorrow.fajr);
  }

  final Map<Prayer, DateTime> times;
  final Prayer next;
  final DateTime nextAt;

  /// True once a prayer's time has passed today.
  bool passed(Prayer p, DateTime now) => !times[p]!.isAfter(now);
}

// ---------------------------------------------------------------------------
// Today's routines and the streak
// ---------------------------------------------------------------------------

/// Which goals were done on each day, keyed by [dayKey]. Saved on the phone.
class ActivityNotifier extends Notifier<Map<String, Set<Goal>>> {
  static const storageKey = 'home.activity';

  @override
  Map<String, Set<Goal>> build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(storageKey);
    if (raw == null) {
      // First open after onboarding: the first task counts for today.
      final a = ref.read(onboardingProvider);
      if (a.firstTaskDone && a.goals.contains(Goal.readQuran)) {
        final first = {
          dayKey(ref.read(clockProvider)()): {Goal.readQuran},
        };
        _save(first);
        return first;
      }
      return {};
    }
    try {
      return {
        for (final MapEntry(:key, :value)
            in (jsonDecode(raw) as Map<String, dynamic>).entries)
          key: {
            for (final g in (value as List).cast<String>())
              ?Goal.values.asNameMap()[g],
          },
      };
    } on Object {
      return {};
    }
  }

  void _save(Map<String, Set<Goal>> v) {
    ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode({
            for (final MapEntry(:key, :value) in v.entries)
              if (value.isNotEmpty) key: [for (final g in value) g.name],
          }),
        );
  }

  /// Forgets [goal] on every day (its goal was deleted).
  void forget(Goal goal) {
    final next = {
      for (final MapEntry(:key, :value) in state.entries)
        key: {...value}..remove(goal),
    };
    _save(next);
    state = next;
  }

  void toggle(DateTime day, Goal goal) {
    final key = dayKey(day);
    final done = {...?state[key]};
    if (!done.remove(goal)) done.add(goal);
    final next = {...state, key: done};
    _save(next);
    state = next;
  }
}

final activityProvider =
    NotifierProvider<ActivityNotifier, Map<String, Set<Goal>>>(
      ActivityNotifier.new,
    );

typedef Streak = ({int days, int total});

/// The current streak and all active days. A day is active when at least one
/// routine is done. One missed day never breaks the streak; two in a row do.
/// Today doesn't count as missed until it is over.
Streak streakOf(Iterable<DateTime> activeDays, DateTime today) {
  final active = {for (final d in activeDays) dayOf(d)};
  if (active.isEmpty) return (days: 0, total: 0);
  final earliest = active.reduce((a, b) => a.isBefore(b) ? a : b);
  var d = dayOf(today);
  if (!active.contains(d)) d = DateTime(d.year, d.month, d.day - 1);
  var days = 0, misses = 0;
  while (!d.isBefore(earliest)) {
    if (active.contains(d)) {
      days++;
      misses = 0;
    } else if (++misses >= 2) {
      break;
    }
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return (days: days, total: active.length);
}
