import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;

/// Worker that stores community events in Cloudflare D1.
///
/// Empty until the app is run with `--dart-define=TADABR_COMMUNITY_URL=...`.
/// With no URL, [MemoryCommunityApi] keeps events for this run only.
const communityUrl = String.fromEnvironment('TADABR_COMMUNITY_URL');

/// Kinds a person can post. [filter] is the chip on the list.
class EventKind {
  const EventKind(this.value, this.filter);

  final String value;
  final String filter;
}

const eventKinds = <EventKind>[
  EventKind('Talk', 'Talks'),
  EventKind('Class', 'Classes'),
  EventKind('Halaqa', 'Halaqa'),
  EventKind('Iftar', 'Iftar'),
  EventKind('Eid', 'Eid'),
  EventKind('Sisters', 'Sisters'),
  EventKind('Youth', 'Youth'),
  EventKind('Charity', 'Charity'),
];

const communityTimes = <String>[
  'After Fajr',
  'After Dhuhr',
  'After Asr',
  'After Maghrib',
  'After Isha',
  "After Jumu'ah",
];

const communityCountries = <String>[
  'United Kingdom',
  'Ireland',
  'United States',
  'Canada',
  'Nigeria',
  'Pakistan',
  'Bangladesh',
  'India',
  'Saudi Arabia',
  'United Arab Emirates',
  'Egypt',
  'Turkey',
  'Indonesia',
  'Malaysia',
];

/// The worker rejected the call, or it could not be reached.
class CommunityException implements Exception {
  const CommunityException({
    this.missing = false,
    this.duplicate = false,
    this.existing,
  });

  /// The event is gone, or was never there.
  final bool missing;

  /// Someone already listed this event for the same day and place.
  final bool duplicate;

  /// The listing that was kept.
  final CommunityEvent? existing;
}

/// Letters and digits only, so "Al-Kahf" and "al kahf" are the same event.
String foldEventText(String value) {
  final folded = value
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return folded.startsWith('the ') ? folded.substring(4) : folded;
}

class CommunityDraft {
  const CommunityDraft({
    required this.country,
    required this.title,
    required this.type,
    required this.startsOn,
    required this.timeLabel,
    required this.place,
    required this.area,
    this.about = '',
    this.link,
  });

  final String country;
  final String title;
  final String type;
  final DateTime startsOn;
  final String timeLabel;
  final String place;
  final String area;
  final String about;
  final String? link;
}

class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.country,
    required this.title,
    required this.type,
    required this.startsAt,
    required this.timeLabel,
    required this.place,
    required this.area,
    required this.about,
    required this.posterName,
    required this.createdAt,
    required this.going,
    required this.goingByMe,
    required this.mine,
    this.timeDetail,
    this.link,
    this.alsoShared = 0,
  });

  factory CommunityEvent.fromJson(Map<String, dynamic> json) {
    final detail = json['timeDetail'] as String?;
    final link = json['link'] as String?;
    return CommunityEvent(
      id: json['id'] as String,
      country: json['country'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      startsAt: DateTime.parse(json['startsAt'] as String),
      timeLabel: json['timeLabel'] as String,
      timeDetail: (detail == null || detail.isEmpty) ? null : detail,
      place: json['place'] as String,
      area: json['area'] as String,
      about: json['about'] as String? ?? '',
      link: (link == null || link.isEmpty) ? null : link,
      posterName: json['posterName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      going: (json['going'] as num?)?.toInt() ?? 0,
      goingByMe: json['goingByMe'] == true || json['goingByMe'] == 1,
      mine: json['mine'] == true || json['mine'] == 1,
      alsoShared: (json['alsoShared'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String country;
  final String title;
  final String type;
  final DateTime startsAt;
  final String timeLabel;
  final String? timeDetail;
  final String place;
  final String area;
  final String about;
  final String? link;
  final String posterName;
  final DateTime createdAt;
  final int going;
  final bool goingByMe;
  final bool mine;

  /// Other people who tried to post this same event.
  final int alsoShared;

  String get whenLine => (timeDetail == null || timeDetail!.isEmpty)
      ? timeLabel
      : '$timeLabel · $timeDetail';
}

/// "East London Mosque, London" becomes a venue and an area.
({String place, String area}) splitPlace(String raw, String country) {
  final trimmed = raw.trim();
  final comma = trimmed.lastIndexOf(',');
  if (comma <= 0 || comma >= trimmed.length - 1) {
    return (place: trimmed, area: country);
  }
  final place = trimmed.substring(0, comma).trim();
  final area = trimmed.substring(comma + 1).trim();
  if (place.isEmpty || area.isEmpty) return (place: trimmed, area: country);
  return (place: place, area: area);
}

abstract class CommunityApi {
  Future<List<CommunityEvent>> events({
    required String country,
    required String device,
    String? type,
  });

  Future<CommunityEvent> event(String id, {required String device});

  Future<CommunityEvent> create(
    CommunityDraft draft, {
    required String device,
    required String poster,
  });

  Future<CommunityEvent> toggleGoing(String id, {required String device});

  Future<void> report(String id, {required String device});

  Future<void> delete(String id, {required String device});
}

class MemoryCommunityApi implements CommunityApi {
  final List<_Stored> _rows = [];
  var _n = 0;

  @override
  Future<List<CommunityEvent>> events({
    required String country,
    required String device,
    String? type,
  }) async {
    final today = _today();
    return [
      for (final row in _rows)
        if (!row.hidden &&
            row.country == country &&
            !row.startsAt.isBefore(today) &&
            (type == null || row.type == type))
          row.view(device),
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Future<CommunityEvent> event(String id, {required String device}) async {
    final row = _open(id);
    return row.view(device);
  }

  @override
  Future<CommunityEvent> create(
    CommunityDraft draft, {
    required String device,
    required String poster,
  }) async {
    _check(draft, device, poster);
    final existing = _duplicate(draft);
    if (existing != null) {
      if (existing.posterDevice != device) existing.mentions.add(device);
      throw CommunityException(
        duplicate: true,
        existing: existing.view(device),
      );
    }
    final row = _Stored(
      id: 'evt-${++_n}',
      country: draft.country.trim(),
      title: draft.title.trim(),
      type: draft.type,
      startsAt: DateTime(
        draft.startsOn.year,
        draft.startsOn.month,
        draft.startsOn.day,
        12,
      ),
      timeLabel: draft.timeLabel.trim(),
      place: draft.place.trim(),
      area: draft.area.trim(),
      about: draft.about.trim(),
      link: draft.link,
      posterName: poster.trim(),
      posterDevice: device,
      createdAt: DateTime.now(),
      countryKey: foldEventText(draft.country),
      titleKey: foldEventText(draft.title),
      placeKey: foldEventText(draft.place),
    );
    _rows.add(row);
    return row.view(device);
  }

  @override
  Future<CommunityEvent> toggleGoing(
    String id, {
    required String device,
  }) async {
    final row = _open(id);
    if (row.going.contains(device)) {
      row.going.remove(device);
    } else {
      row.going.add(device);
    }
    return row.view(device);
  }

  @override
  Future<void> report(String id, {required String device}) async {
    final row = _open(id);
    if (row.posterDevice == device) throw const CommunityException();
    row.reports.add(device);
    if (row.reports.length >= 3) row.hidden = true;
  }

  @override
  Future<void> delete(String id, {required String device}) async {
    final row = _open(id);
    if (row.posterDevice != device) throw const CommunityException();
    _rows.remove(row);
  }

  _Stored _open(String id) {
    for (final row in _rows) {
      if (row.id == id && !row.hidden) return row;
    }
    throw const CommunityException(missing: true);
  }

  void _check(CommunityDraft draft, String device, String poster) {
    final known = eventKinds.any((kind) => kind.value == draft.type);
    final day = DateTime(
      draft.startsOn.year,
      draft.startsOn.month,
      draft.startsOn.day,
    );
    final link = draft.link;
    if (device.length < 8 ||
        device.length > 80 ||
        !known ||
        draft.country.trim().isEmpty ||
        draft.title.trim().isEmpty ||
        draft.title.trim().length > 120 ||
        draft.timeLabel.trim().isEmpty ||
        draft.place.trim().isEmpty ||
        draft.area.trim().isEmpty ||
        draft.about.trim().length > 2000 ||
        poster.trim().isEmpty ||
        day.isBefore(_today()) ||
        (link != null &&
            (link.length > 300 ||
                (!link.startsWith('https://') &&
                    !link.startsWith('http://'))))) {
      throw const CommunityException();
    }
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  _Stored? _duplicate(CommunityDraft draft) {
    final country = foldEventText(draft.country);
    final title = foldEventText(draft.title);
    final place = foldEventText(draft.place);
    final day = DateTime(
      draft.startsOn.year,
      draft.startsOn.month,
      draft.startsOn.day,
    );
    for (final row in _rows) {
      final sameDay =
          row.startsAt.year == day.year &&
          row.startsAt.month == day.month &&
          row.startsAt.day == day.day;
      if (!row.hidden &&
          row.countryKey == country &&
          row.titleKey == title &&
          row.placeKey == place &&
          sameDay) {
        return row;
      }
    }
    return null;
  }
}

class _Stored {
  _Stored({
    required this.id,
    required this.country,
    required this.title,
    required this.type,
    required this.startsAt,
    required this.timeLabel,
    required this.place,
    required this.area,
    required this.about,
    required this.link,
    required this.posterName,
    required this.posterDevice,
    required this.createdAt,
    required this.countryKey,
    required this.titleKey,
    required this.placeKey,
  });

  final String id;
  final String country;
  final String title;
  final String type;
  final DateTime startsAt;
  final String timeLabel;
  final String place;
  final String area;
  final String about;
  final String? link;
  final String posterName;
  final String posterDevice;
  final DateTime createdAt;
  final String countryKey;
  final String titleKey;
  final String placeKey;
  final Set<String> going = {};
  final Set<String> reports = {};
  final Set<String> mentions = {};
  bool hidden = false;

  CommunityEvent view(String device) => CommunityEvent(
    id: id,
    country: country,
    title: title,
    type: type,
    startsAt: startsAt,
    timeLabel: timeLabel,
    place: place,
    area: area,
    about: about,
    link: link,
    posterName: posterName,
    createdAt: createdAt,
    going: going.length,
    goingByMe: going.contains(device),
    mine: posterDevice == device,
    alsoShared: mentions.length,
  );
}

class HttpCommunityApi implements CommunityApi {
  HttpCommunityApi(String base) : base = _trim(base);

  final String base;

  static String _trim(String base) =>
      base.endsWith('/') ? base.substring(0, base.length - 1) : base;

  @override
  Future<List<CommunityEvent>> events({
    required String country,
    required String device,
    String? type,
  }) async {
    final decoded = await _json(
      'GET',
      Uri.parse('$base/events')
          .replace(queryParameters: {'country': country, 'type': ?type}),
      device: device,
    );
    final raw = decoded['events'];
    if (raw is! List) throw const CommunityException();
    return [
      for (final item in raw)
        CommunityEvent.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  @override
  Future<CommunityEvent> event(String id, {required String device}) async {
    final decoded = await _json(
      'GET',
      Uri.parse('$base/events/$id'),
      device: device,
    );
    return CommunityEvent.fromJson(decoded);
  }

  @override
  Future<CommunityEvent> create(
    CommunityDraft draft, {
    required String device,
    required String poster,
  }) async {
    final decoded = await _json(
      'POST',
      Uri.parse('$base/events'),
      device: device,
      body: {
        'country': draft.country,
        'title': draft.title,
        'type': draft.type,
        'startsOn': _ymd(draft.startsOn),
        'timeLabel': draft.timeLabel,
        'place': draft.place,
        'area': draft.area,
        'about': draft.about,
        'link': draft.link,
        'posterName': poster,
      },
    );
    return CommunityEvent.fromJson(decoded);
  }

  @override
  Future<CommunityEvent> toggleGoing(
    String id, {
    required String device,
  }) async {
    final decoded = await _json(
      'POST',
      Uri.parse('$base/events/$id/going'),
      device: device,
    );
    return CommunityEvent.fromJson(decoded);
  }

  @override
  Future<void> report(String id, {required String device}) {
    return _send('POST', Uri.parse('$base/events/$id/report'), device: device);
  }

  @override
  Future<void> delete(String id, {required String device}) {
    return _send('DELETE', Uri.parse('$base/events/$id'), device: device);
  }

  Future<Map<String, dynamic>> _json(
    String method,
    Uri uri, {
    required String device,
    Object? body,
  }) async {
    final (status, text) = await _request(
      method,
      uri,
      device: device,
      body: body,
    );
    if (status == 404) throw const CommunityException(missing: true);
    if (status == 409) throw _duplicateFrom(text);
    if (status < 200 || status >= 300) throw const CommunityException();
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) throw const CommunityException();
      return decoded;
    } on FormatException {
      throw const CommunityException();
    }
  }

  CommunityException _duplicateFrom(String text) {
    try {
      final decoded = jsonDecode(text);
      final event = decoded is Map<String, dynamic> ? decoded['event'] : null;
      return CommunityException(
        duplicate: true,
        existing: event is Map
            ? CommunityEvent.fromJson(Map<String, dynamic>.from(event))
            : null,
      );
    } on FormatException {
      return const CommunityException(duplicate: true);
    }
  }

  Future<void> _send(String method, Uri uri, {required String device}) async {
    final (status, _) = await _request(method, uri, device: device);
    if (status == 404) throw const CommunityException(missing: true);
    if (status < 200 || status >= 300) throw const CommunityException();
  }

  Future<(int, String)> _request(
    String method,
    Uri uri, {
    required String device,
    Object? body,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.openUrl(method, uri);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (device.isNotEmpty) req.headers.set('x-device', device);
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(body));
      }
      final res = await req.close().timeout(const Duration(seconds: 15));
      final text = await res.transform(utf8.decoder).join();
      return (res.statusCode, text);
    } on SocketException {
      throw const CommunityException();
    } on TimeoutException {
      throw const CommunityException();
    } on HttpException {
      throw const CommunityException();
    } finally {
      client.close();
    }
  }

  String _ymd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

final communityApiProvider = Provider<CommunityApi>((ref) {
  if (communityUrl.isEmpty) return MemoryCommunityApi();
  return HttpCommunityApi(communityUrl);
});

/// This phone, until there is an account. Owns events and "I'm going".
final communityDeviceProvider = FutureProvider<String>((ref) async {
  final prefs = ref.watch(sharedPreferencesProvider);
  final saved = prefs.getString('community.device');
  if (saved != null && saved.length >= 8) return saved;
  final random = Random.secure();
  final id = List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  await prefs.setString('community.device', id);
  return id;
});

class CommunityCountry extends Notifier<String> {
  static const key = 'community.country';

  @override
  String build() =>
      ref.watch(sharedPreferencesProvider).getString(key) ?? 'United Kingdom';

  Future<void> choose(String country) async {
    final trimmed = country.trim();
    if (trimmed.isEmpty || trimmed.length > 60) return;
    await ref.read(sharedPreferencesProvider).setString(key, trimmed);
    state = trimmed;
  }
}

final communityCountryProvider = NotifierProvider<CommunityCountry, String>(
  CommunityCountry.new,
);

class CommunityFilter {
  const CommunityFilter.all() : type = null, week = false;

  const CommunityFilter.week() : type = null, week = true;

  const CommunityFilter.type(this.type) : week = false;

  final String? type;
  final bool week;

  @override
  bool operator ==(Object other) =>
      other is CommunityFilter && other.type == type && other.week == week;

  @override
  int get hashCode => Object.hash(type, week);
}

class CommunityFilterController extends Notifier<CommunityFilter> {
  @override
  CommunityFilter build() => const CommunityFilter.all();

  void select(CommunityFilter filter) => state = filter;
}

final communityFilterProvider =
    NotifierProvider<CommunityFilterController, CommunityFilter>(
      CommunityFilterController.new,
    );

final communityEventsProvider = FutureProvider<List<CommunityEvent>>((
  ref,
) async {
  final country = ref.watch(communityCountryProvider);
  final filter = ref.watch(communityFilterProvider);
  final device = await ref.watch(communityDeviceProvider.future);
  return ref
      .watch(communityApiProvider)
      .events(country: country, device: device, type: filter.type);
});

final communityEventProvider = FutureProvider.family<CommunityEvent, String>((
  ref,
  id,
) async {
  final device = await ref.watch(communityDeviceProvider.future);
  return ref.watch(communityApiProvider).event(id, device: device);
});
