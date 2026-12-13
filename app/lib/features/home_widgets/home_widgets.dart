import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/hadith/hadith_providers.dart';
import '../../data/hadith/hadith_text.dart';
import '../../data/user/user_providers.dart' show DuaCard;
import '../../l10n/generated/app_localizations.dart';
import '../../native/android_bridge.dart';
import '../cards/cards.dart';
import '../goals/goals.dart';
import '../goals/manage_goals_screen.dart'
    show activeGoalsProvider, goalKindOf, goalName;
import '../goals/today.dart';
import '../hadith/daily_duas.dart' show dailyArabicTextProvider;
import '../hadith/dua_of_the_day.dart' show duasForAnyDay;
import '../hadith/hadith_detail.dart'
    show hadithOfDayBook, hadithOfDayCount, hadithRoute;
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart' show QuranGoalKind;

/// The Android home-screen widgets (HomeWidgets.kt): today's goals, a hadith
/// and a dua a day. The daily ones are sent as the whole list taken in turn,
/// so they change at midnight without the app being opened.

/// One text of a daily widget.
typedef WidgetText = ({
  String arabic,
  String english,
  String reference,
  String route,
});

/// A goal as its widget shows it: [zero] is its label on a new day.
typedef WidgetGoal = ({
  String name,
  String label,
  String zero,
  bool done,
  bool weekly,
});

/// Today's goals and dua card routines, in Home's order.
final widgetGoalsProvider = Provider<List<WidgetGoal>>((ref) {
  final l = lookupAppLocalizations(const Locale('en'));
  final today = dayOf(ref.watch(clockProvider)());
  final done = ref.watch(doneTodayProvider);
  final saved = ref.watch(goalsProvider).value ?? const {};
  final progress = ref.watch(goalProgressProvider);

  (String, String) labels(String? kind) {
    final g = saved[kind];
    final p = progress[kind];
    if (g == null || p == null) return ('', '');
    String at(int n) => !g.isQuran
        ? l.homeHadithCount(n, p.target)
        : g.quranMeasure == QuranGoalKind.minutes
        ? l.homeQuranMinutes(n, p.target)
        : l.homeQuranPages(n, p.target);
    return (at(p.done.clamp(0, p.target)), at(0));
  }

  return [
    for (final g in ref.watch(activeGoalsProvider))
      if (labels(goalKindOf(g)) case (final label, final zero))
        (
          name: goalName(l, g),
          label: label,
          zero: zero,
          done: goalDoneToday(done, g),
          weekly: saved[goalKindOf(g)]?.period == GoalPer.week,
        ),
    for (final card in ref.watch(cardsProvider).value ?? const <DuaCard>[])
      if (saved[cardGoalKey(card.id)] case final g?
          when routineIsOn(g.weekdays, today))
        (
          name: card.name,
          label: '',
          zero: '',
          done: done.contains('card:${card.id}'),
          weekly: false,
        ),
  ];
});

/// The Forty Hadith, in the order of the Hadith tab's hadith of the day.
final widgetHadithProvider = FutureProvider<List<WidgetText>>((ref) async {
  if (ref.watch(hadithDbProvider) == null) return const [];
  final book = await ref.watch(hadithBookProvider(hadithOfDayBook).future);
  return [
    for (var n = 1; n <= hadithOfDayCount; n++)
      if (await ref.watch(hadithInBookProvider((hadithOfDayBook, n)).future)
          case final h?)
        (
          arabic: h.arabic.trim(),
          // A widget never shows more than this.
          english: _short(h.english),
          reference: '${book?.nameEn ?? ''} ${h.number}'.trim(),
          route: hadithRoute(h.hadithId),
        ),
  ];
});

/// The duas of the day, in turn. A dua with a passage of the Quran in it
/// leaves its Arabic out: a widget can't use the app's Quran font.
final widgetDuasProvider = FutureProvider<List<WidgetText>>((ref) async {
  if (ref.watch(hadithDbProvider) == null) return const [];
  final l = lookupAppLocalizations(const Locale('en'));
  final out = <WidgetText>[];
  for (final n in duasForAnyDay) {
    final d = await ref.watch(dailyDuaProvider(n).future);
    if (d == null) continue;
    final parts = await ref.watch(dailyPartsProvider(n).future);
    out.add((
      arabic: parts.any((p) => p.text$ == null)
          ? ''
          : (await ref.watch(dailyArabicTextProvider(n).future)).trim(),
      english: _short(d.translation.trim()),
      reference: l.cardDailyKind,
      route: '/hadith/daily/dua/$n',
    ));
  }
  return out;
});

String _short(String s) =>
    s.length <= 700 ? s : '${s.substring(0, 700).trimRight()}…';

/// The widgets' content as HomeWidgets.kt reads it. A list's entry for a day
/// is the days since 1970 less its start, modulo its length.
String widgetsJson({
  required DateTime today,
  required List<WidgetGoal> goals,
  required List<WidgetText> hadith,
  required List<WidgetText> duas,
}) {
  Map<String, String> text(WidgetText t) => {
    'arabic': t.arabic,
    'english': t.english,
    'reference': t.reference,
    'route': t.route,
  };
  return jsonEncode({
    'goals': {
      'day': dayKey(today),
      'items': [
        for (final g in goals)
          {
            'name': g.name,
            'label': g.label,
            'zero': g.zero,
            'done': g.done,
            'weekly': g.weekly,
          },
      ],
    },
    'hadith': hadith.map(text).toList(),
    'hadithStart': 0,
    'duas': duas.map(text).toList(),
    'duasStart': 0,
  });
}

/// Keeps the widgets in step with the app. Sits at the app's root, on
/// Android only; draws nothing.
class HomeWidgetsSync extends ConsumerStatefulWidget {
  const HomeWidgetsSync({super.key});

  @override
  ConsumerState<HomeWidgetsSync> createState() => _HomeWidgetsSyncState();
}

class _HomeWidgetsSyncState extends ConsumerState<HomeWidgetsSync> {
  Timer? _debounce;
  String? _sent;
  late final _life = AppLifecycleListener(onResume: _send);

  @override
  void initState() {
    super.initState();
    _life;
    _send();
  }

  @override
  void dispose() {
    _life.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _send() {
    if (!AndroidBridge.available) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 1), () {
      if (!mounted || !ref.read(goalProgressReadyProvider)) return;
      final json = widgetsJson(
        today: dayOf(ref.read(clockProvider)()),
        goals: ref.read(widgetGoalsProvider),
        hadith: ref.read(widgetHadithProvider).value ?? const [],
        duas: ref.read(widgetDuasProvider).value ?? const [],
      );
      if (json == _sent) return;
      _sent = json;
      AndroidBridge.setWidgets(json);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (AndroidBridge.available) {
      ref
        ..listen(goalProgressReadyProvider, (_, _) => _send())
        ..listen(widgetGoalsProvider, (_, _) => _send())
        ..listen(widgetHadithProvider, (_, _) => _send())
        ..listen(widgetDuasProvider, (_, _) => _send());
    }
    return const SizedBox.shrink();
  }
}
