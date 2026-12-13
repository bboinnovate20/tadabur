import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/user/user_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../native/android_bridge.dart';
import '../cards/cards.dart' show cardOfGoal, cardsProvider, weekdayBit;
import '../home/home_state.dart';
import '../home/widgets/prayer_card.dart' show prayerName;
import '../onboarding/onboarding_state.dart'
    show Goal, Prayer, sharedPreferencesProvider;
import 'goals.dart';
import 'manage_goals_screen.dart' show goalName;
import 'reminder_texts.dart';
import 'reminders.dart';

/// Reminders become notifications on the phone. The next week is scheduled
/// again whenever the reminders, goals, progress or location change, and
/// when the app comes back: a goal done today is not reminded again today.

/// One notification to schedule. [tasks] is what is due; [text] the verse or
/// hadith under it; [route] where Begin opens. [prayer] is a prayer time
/// with nothing due.
typedef PlannedReminder = ({
  int id,
  DateTime at,
  String title,
  List<String> tasks,
  ReminderText? text,
  String route,
  bool prayer,
});

/// The most scheduled at once on iOS (it keeps 64), over a week.
const maxPlanned = 60;

/// Android has no such limit: two weeks, all day.
const maxPlannedAndroid = 200;

/// The notifications for the next [days] days from [now]. General times
/// ('' in [reminders]) remind of every goal without times of its own; a
/// goal's own times remind of it alone. With [prayerTimes], each prayer's
/// time too; a routine due at that same minute is in the same notification.
/// Prayer times need [location]; without it, they wait.
List<PlannedReminder> planReminders({
  required DateTime now,
  required Map<String, List<GoalReminder>> reminders,
  required Map<String, UserGoal> goals,
  required Map<String, GoalProgress> progress,
  required Map<String, String> names,
  required PrayerLocation? location,
  required AppLocalizations l,
  ReminderTexts texts = noReminderTexts,
  bool prayerTimes = false,
  int days = 7,
  int most = maxPlanned,
}) {
  final today = dayOf(now);
  // By minute: what is due then.
  final due = <DateTime, ({Prayer? prayer, bool general, Set<String> goals})>{};
  void add(
    DateTime at, {
    Prayer? prayer,
    bool general = false,
    Iterable<String> kinds = const [],
  }) {
    if (!at.isAfter(now)) return;
    final key = DateTime(at.year, at.month, at.day, at.hour, at.minute);
    final old = due[key];
    due[key] = (
      prayer: prayer ?? old?.prayer,
      general: general || (old?.general ?? false),
      goals: {...?old?.goals, ...kinds},
    );
  }

  for (var d = 0; d < days; d++) {
    final day = DateTime(today.year, today.month, today.day + d);
    final prayers = location == null
        ? null
        : PrayerDay.at(location, day.add(const Duration(minutes: 1))).times;

    bool isDue(UserGoal g) {
      final card = cardOfGoal(g.kind);
      if (card != null &&
          g.weekdays != 0 &&
          g.weekdays & weekdayBit(day.weekday) == 0) {
        return false;
      }
      // Met in its current period: today for a daily goal, the whole week
      // for a weekly one.
      final p = progress[g.kind];
      final met = p != null && p.target > 0 && p.done >= p.target;
      if (!met) return true;
      return periodStart(g.period, day) != periodStart(g.period, today);
    }

    if (prayerTimes && prayers != null) {
      for (final MapEntry(key: p, value: at) in prayers.entries) {
        add(at, prayer: p);
      }
    }
    for (final MapEntry(key: goal, value: times) in reminders.entries) {
      final covered = [
        for (final g in goals.values)
          if (goal.isEmpty
              ? (reminders[g.kind]?.isEmpty ?? true)
              : g.kind == goal)
            if (isDue(g) && names[g.kind] != null) g.kind,
      ];
      if (covered.isEmpty) continue;
      for (final r in times) {
        final t = timeOf(r);
        final DateTime at;
        if (t.prayer case final prayer?) {
          final base = prayers?[prayer];
          if (base == null) continue;
          at = base.add(Duration(minutes: t.offset));
        } else {
          at = DateTime(day.year, day.month, day.day, 0, t.minuteOfDay ?? 0);
        }
        add(at, general: goal.isEmpty, kinds: covered);
      }
    }
  }

  final times = due.keys.toList()..sort();
  return [
    for (final (i, at) in times.take(most).indexed)
      if (due[at]! case final x)
        (
          id: i,
          at: at,
          title: x.prayer != null
              ? l.reminderPrayerTime(prayerName(l, x.prayer!))
              : x.general || x.goals.length > 1
              ? l.reminderRoutineReady
              : names[x.goals.first]!,
          tasks: x.prayer == null && !x.general && x.goals.length == 1
              ? const []
              : [for (final g in x.goals) names[g]!],
          text: x.prayer != null
              ? texts.forPrayer(x.prayer!, at)
              : texts.forRoutine(at),
          route: x.goals.length == 1 && x.goals.first == quranGoalKey
              ? '/goal/quran'
              : '/home',
          prayer: x.goals.isEmpty,
        ),
  ];
}

/// The phone's notifications. Every call is safe where the plugin is
/// missing (tests): nothing is shown and [enabled] is null.
class ReminderNotifications {
  ReminderNotifications();

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;
  var _cleared = false;

  Future<bool> _init() => _ready ??= () async {
    try {
      tz_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      await _plugin.initialize(
        settings: const InitializationSettings(
          // The status bar draws the icon's shape in white: the themed
          // (monochrome) layer of the app icon.
          android: AndroidInitializationSettings(
            '@drawable/ic_launcher_monochrome',
          ),
          // Asked for when reminders are chosen, not at launch.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      return true;
    } on MissingPluginException {
      return false;
    } on UnsupportedError {
      return false;
    }
  }();

  /// Whether notifications may be shown; null if unknown.
  Future<bool?> enabled() async {
    if (!await _init()) return null;
    if (Platform.isAndroid) {
      return _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
    }
    if (Platform.isIOS) {
      final o = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      return o?.isEnabled;
    }
    return null;
  }

  /// Asks the person; true if allowed.
  Future<bool> request() async {
    if (!await _init()) return false;
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    if (Platform.isIOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }
    return false;
  }

  /// The phone's notification settings for the app (after "Don't allow").
  Future<void> openSettings() async {
    if (await _init()) await _plugin.openAppNotificationSettings();
  }

  /// Whether a reminder may cover the screen; null where there is no such
  /// thing (iOS).
  bool? canFullScreen() =>
      AndroidBridge.available ? AndroidBridge.canFullScreen() : null;
  void openFullScreenSettings() {
    if (AndroidBridge.available) AndroidBridge.openFullScreenSettings();
  }

  /// Whether Android lets the alarms go off on the minute.
  bool canExact() => !AndroidBridge.available || AndroidBridge.canExact();
  void openExactSettings() {
    if (AndroidBridge.available) AndroidBridge.openExactSettings();
  }

  /// Replaces every scheduled notification with [plan]. Android shows them
  /// natively (Reminders.kt), over the lock screen with [fullScreen].
  Future<void> schedule(
    List<PlannedReminder> plan, {
    bool fullScreen = false,
  }) async {
    if (!await _init()) return;
    if (AndroidBridge.available) {
      // Those an older version of the app had scheduled with the plugin.
      if (!_cleared) {
        _cleared = true;
        await _plugin.cancelAll();
      }
      AndroidBridge.setReminders(remindersJson(plan, fullScreen: fullScreen));
      return;
    }
    await _plugin.cancelAll();
    for (final r in plan) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: const NotificationDetails(
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: [
          if (r.tasks.isNotEmpty) r.tasks.map((t) => '•  $t').join('\n'),
          if (r.text case final t?) '${t.english}\n${t.reference}',
        ].join('\n\n'),
        payload: r.route,
      );
    }
  }
}

/// The plan as Reminders.kt reads it.
String remindersJson(
  List<PlannedReminder> plan, {
  required bool fullScreen,
}) {
  final l = lookupAppLocalizations(const Locale('en'));
  return jsonEncode({
    'fullScreen': fullScreen,
    'labels': {
      'begin': l.reminderBegin,
      'later': l.reminderLater,
      'close': l.reminderClose,
      'routineChannel': l.tabRoutine,
      'prayerChannel': l.reminderPrayers,
    },
    'items': [
      for (final r in plan)
        {
          'id': r.id,
          'at': r.at.millisecondsSinceEpoch,
          'kind': r.prayer ? 'prayer' : 'routine',
          'title': r.title,
          'tasks': r.tasks,
          'arabic': r.text?.arabic ?? '',
          'english': r.text?.english ?? '',
          'reference': r.text?.reference ?? '',
          'route': r.route,
        },
    ],
  });
}

final reminderNotificationsProvider = Provider<ReminderNotifications>(
  (ref) => ReminderNotifications(),
);

/// What the person chose for reminders, and what the phone allows.
/// [fullScreenAllowed] is null where reminders can't cover the screen.
typedef ReminderOptions = ({
  bool prayers,
  bool fullScreen,
  bool? fullScreenAllowed,
  bool exact,
});

class ReminderOptionsNotifier extends Notifier<ReminderOptions> {
  static const _prayers = 'reminders.prayerTimes';
  static const _fullScreen = 'reminders.fullScreen';

  ReminderOptions _read() {
    final prefs = ref.read(sharedPreferencesProvider);
    final n = ref.read(reminderNotificationsProvider);
    return (
      prayers: prefs.getBool(_prayers) ?? false,
      fullScreen: prefs.getBool(_fullScreen) ?? false,
      fullScreenAllowed: n.canFullScreen(),
      exact: n.canExact(),
    );
  }

  @override
  ReminderOptions build() => _read();

  /// Back from the phone's settings.
  void refresh() => state = _read();

  Future<void> setPrayers(bool on) async {
    await ref.read(sharedPreferencesProvider).setBool(_prayers, on);
    state = _read();
    // Prayer times need to know where the phone is.
    if (on && ref.read(prayerLocationProvider) == null) {
      await ref.read(prayerLocationProvider.notifier).locate();
    }
  }

  /// Android 14 and later ask in the phone's settings.
  Future<void> setFullScreen(bool on) async {
    await ref.read(sharedPreferencesProvider).setBool(_fullScreen, on);
    state = _read();
    if (on && state.fullScreenAllowed == false) {
      ref.read(reminderNotificationsProvider).openFullScreenSettings();
    }
  }

  void allowExact() =>
      ref.read(reminderNotificationsProvider).openExactSettings();
}

final reminderOptionsProvider =
    NotifierProvider<ReminderOptionsNotifier, ReminderOptions>(
      ReminderOptionsNotifier.new,
    );

/// Whether notifications are allowed; null while unknown or unsupported.
/// Checked again when the app comes back ([NotificationsScheduler]).
class NotificationsEnabled extends AsyncNotifier<bool?> {
  @override
  Future<bool?> build() => ref.read(reminderNotificationsProvider).enabled();

  Future<void> refresh() async {
    state = AsyncData(await ref.read(reminderNotificationsProvider).enabled());
  }

  /// Asks, or opens the settings once the phone no longer asks.
  Future<bool> turnOn() async {
    final n = ref.read(reminderNotificationsProvider);
    final allowed = await n.request();
    if (!allowed) await n.openSettings();
    await refresh();
    return allowed;
  }
}

final notificationsEnabledProvider =
    AsyncNotifierProvider<NotificationsEnabled, bool?>(
      NotificationsEnabled.new,
    );

/// Goal kind → its name in a notification.
final _goalNamesProvider = Provider<Map<String, String>>((ref) {
  final l = lookupAppLocalizations(const Locale('en'));
  final goals = ref.watch(goalsProvider).value ?? const {};
  final cards = {
    for (final c in ref.watch(cardsProvider).value ?? const <DuaCard>[])
      c.id: c.name,
  };
  return {
    for (final g in goals.values)
      g.kind: switch (g.kind) {
        quranGoalKey => goalName(l, Goal.readQuran),
        hadithGoalKey => goalName(l, Goal.hadith),
        _ => cards[cardOfGoal(g.kind)] ?? '',
      },
  }..removeWhere((_, v) => v.isEmpty);
});

/// Keeps the scheduled notifications in step with the reminders. Sits at
/// the app's root; draws nothing.
class NotificationsScheduler extends ConsumerStatefulWidget {
  const NotificationsScheduler({super.key});

  @override
  ConsumerState<NotificationsScheduler> createState() =>
      _NotificationsSchedulerState();
}

class _NotificationsSchedulerState extends ConsumerState<NotificationsScheduler>
    with WidgetsBindingObserver {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the settings, or a new day: check and plan again.
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationsEnabledProvider.notifier).refresh();
      ref.read(reminderOptionsProvider.notifier).refresh();
      _plan();
    }
  }

  void _plan() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      if (ref.read(notificationsEnabledProvider).value != true) return;
      final reminders = ref.read(remindersProvider).value;
      final goals = ref.read(goalsProvider).value;
      if (reminders == null || goals == null) return;
      final options = ref.read(reminderOptionsProvider);
      final android = AndroidBridge.available;
      ref
          .read(reminderNotificationsProvider)
          .schedule(
            planReminders(
              now: ref.read(clockProvider)(),
              reminders: reminders,
              goals: goals,
              progress: ref.read(goalProgressProvider),
              names: ref.read(_goalNamesProvider),
              location: ref.read(prayerLocationProvider),
              l: lookupAppLocalizations(const Locale('en')),
              texts: ref.read(reminderTextsProvider).value ?? noReminderTexts,
              prayerTimes: options.prayers,
              days: android ? 14 : 7,
              most: android ? maxPlannedAndroid : maxPlanned,
            ),
            fullScreen: options.fullScreen,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(notificationsEnabledProvider, (_, _) => _plan())
      ..listen(remindersProvider, (_, _) => _plan())
      ..listen(reminderOptionsProvider, (_, _) => _plan())
      ..listen(reminderTextsProvider, (_, _) => _plan())
      ..listen(goalsProvider, (_, _) => _plan())
      ..listen(goalProgressProvider, (_, _) => _plan())
      ..listen(_goalNamesProvider, (_, _) => _plan())
      ..listen(prayerLocationProvider, (_, _) => _plan());
    return const SizedBox.shrink();
  }
}

/// Which prayers the general reminders follow (for the Home card).
Set<Prayer> prayerReminders(Map<String, List<GoalReminder>> reminders) => {
  for (final r in reminders[''] ?? const <GoalReminder>[]) ?timeOf(r).prayer,
};
