import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/screen_tint.dart';
import '../../components/segmented_control.dart';
import '../../components/tadabr_button.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_sheet.dart' show SyncNudge, offerSyncOnce;
import '../cards/cards.dart';
import '../cards/cards_tile.dart';
import '../cards/routine.dart';
import '../home/home_screen.dart' show homeTabBarSpace;
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart';
import '../onboarding/screens/preferences.dart' show dailyDuration;
import '../onboarding/widgets/pickers.dart';
import '../quran/quran_sheet.dart';
import 'delete_goal.dart';
import 'estimates.dart';
import 'goals.dart';
import 'manage_goals_screen.dart';
import 'reminder_list.dart';
import 'reminder_options.dart';
import 'reminders.dart';

/// A goal in words: "2 pages a week", "A khatm in 30 days", "4 hadith a day".
String goalLabel(AppLocalizations l, UserGoal g) {
  final week = g.period == GoalPer.week;
  if (cardOfGoal(g.kind) != null) return routineLabel(l, g.weekdays);
  if (!g.isQuran) return l.goalHadithDaily;
  return switch (g.quranMeasure) {
    QuranGoalKind.pages =>
      week ? l.goalPagesWeekLabel(g.amount) : l.onbGoalPagesLabel(g.amount),
    QuranGoalKind.khatm => l.onbIntentKhatm(g.amount),
    QuranGoalKind.minutes => l.onbIntentMinutes(dailyDuration(l, g.amount)),
  };
}

/// Goals: the Quran goal and the hadith goal, each set or changed here.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key, this.tab = false});

  /// Shown as the Routine tab: no back button, room for the tab bar.
  final bool tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final goals = ref.watch(goalsProvider).value ?? const {};
    final cards = ref.watch(cardsProvider).value ?? const [];
    final reminders = ref.watch(remindersProvider).value ?? const {};
    Widget row(String kind, String title) {
      final g = goals[kind];
      final own = reminders[kind];
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(t.radius.card),
          onTap: () {
            HapticFeedback.selectionClick();
            context.push('/goals/$kind');
          },
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: ScreenTint.cardDecoration(context),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(title, style: t.text.labelL.copyWith(color: c.ink)),
                      Text(
                        g == null ? l.goalNone : goalLabel(l, g),
                        style: t.text.bodyM.copyWith(color: c.muted),
                      ),
                      if (g != null && own != null && own.isNotEmpty)
                        Text(
                          [for (final r in own) reminderText(context, r)]
                              .join(' · '),
                          style: t.text.caption.copyWith(color: c.accent),
                        ),
                    ],
                  ),
                ),
                Icon(
                  g == null ? Icons.add_rounded : Icons.chevron_right_rounded,
                  color: c.muted,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        automaticallyImplyLeading: !tab,
        title: Text(
          tab ? l.tabRoutine : l.goalsTitle,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          tab ? MediaQuery.viewPaddingOf(context).bottom + homeTabBarSpace : 20,
        ),
        children: [
          const _ManageGoals(),
          const SizedBox(height: 24),
          const DuaCardsTile(),
          const SizedBox(height: 24),
          // Dua cards' own routines; the other goals are under Manage goals.
          if (cards.any((card) => goals.containsKey(cardGoalKey(card.id)))) ...[
            Text(l.yourRoutine, style: t.text.displayM.copyWith(color: c.ink)),
            for (final card in cards)
              if (goals.containsKey(cardGoalKey(card.id))) ...[
                const SizedBox(height: 12),
                row(cardGoalKey(card.id), card.name),
              ],
            const SizedBox(height: 24),
          ],
          Text(l.reminderTitle, style: t.text.displayM.copyWith(color: c.ink)),
          const SizedBox(height: 12),
          const ReminderList(goal: ''),
          const SizedBox(height: 12),
          const ReminderOptionsCard(),
        ],
      ),
    );
  }
}

/// When a goal reminds: the shared routine time, or a custom time.
class GoalReminderChoice extends ConsumerWidget {
  const GoalReminderChoice({super.key, required this.goal});
  final String goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final reminders = ref.watch(remindersProvider).value ?? const {};
    final own = reminders[goal] ?? const [];
    // '' is the Routine landing's Reminders: the shared routine times.
    final general = reminders[''] ?? const [];
    final db = ref.read(userDbProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          l.routineReminderTitle,
          style: t.text.overline.copyWith(color: c.muted),
        ),
        Text(
          l.routineReminderHint,
          style: t.text.caption.copyWith(color: c.muted),
        ),
        SegmentedControl<bool>(
          segments: [
            (value: false, label: l.reminderGeneral),
            (value: true, label: l.reminderOwn),
          ],
          selected: own.isNotEmpty,
          onChanged: (mine) async {
            if (!mine) {
              await clearGoalReminders(db, goal);
              return;
            }
            if (!context.mounted) return;
            final time = await pickReminderTime(context);
            if (time != null) await addReminder(db, goal, time);
          },
        ),
        if (own.isNotEmpty)
          ReminderList(goal: goal)
        else
          for (final r in general)
            Text(
              reminderText(context, r),
              style: t.text.bodyM.copyWith(color: c.ink),
            ),
      ],
    );
  }
}

/// A card's routine: how often, when it reminds, and Open card beside remove.
class CardGoalScreen extends ConsumerWidget {
  const CardGoalScreen({super.key, required this.card});
  final int card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final name = ref.watch(cardProvider(card)).value?.name ?? '';
    final key = cardGoalKey(card);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(name, style: t.text.displayM.copyWith(color: c.ink)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (ref.watch(goalsProvider).value?[key] case final g?)
            Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  routineLabel(l, g.weekdays),
                  style: t.text.bodyL.copyWith(color: c.ink),
                ),
                trailing: Icon(Icons.edit_calendar_rounded, color: c.muted),
                onTap: () => showRoutineSheet(context, card),
              ),
            ),
          const SizedBox(height: 16),
          GoalReminderChoice(goal: key),
        ],
      ),
      bottomNavigationBar: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.viewPaddingOf(context).bottom + 12,
          ),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: TadabrButton(
                  label: l.cardOpen,
                  kind: TadabrButtonKind.primary,
                  onPressed: () => context.push('/cards/$card'),
                ),
              ),
              SizedBox(
                width: 54,
                height: 54,
                child: IconButton(
                  tooltip: l.goalRemove,
                  style: IconButton.styleFrom(
                    backgroundColor: c.surface,
                    side: BorderSide(color: c.line),
                    shape: const CircleBorder(),
                    fixedSize: const Size(54, 54),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () async {
                    if (!await confirmDeleteGoal(context, name)) return;
                    await deleteGoalData(ref, kind: key);
                    if (context.mounted) context.pop();
                  },
                  icon: AppIcon.bin(color: c.ink, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sets the Quran goal ([kind] `quran`) or the hadith goal (`hadith`).
class GoalEditScreen extends ConsumerStatefulWidget {
  const GoalEditScreen({super.key, required this.kind});
  final String kind;

  @override
  ConsumerState<GoalEditScreen> createState() => _GoalEditScreenState();
}

class _GoalEditScreenState extends ConsumerState<GoalEditScreen> {
  var _loaded = false;
  var _measure = QuranGoalKind.pages;
  var _per = GoalPer.day;
  var _pages = 2, _days = 30, _minutes = 15, _start = 1;

  bool get _quran => widget.kind == quranGoalKey;

  void _load(UserGoal? g) {
    _loaded = true;
    if (g == null) return;
    _per = g.period;
    _start = g.position;
    if (!g.isQuran) {
      return;
    }
    _measure = g.quranMeasure;
    switch (_measure) {
      case QuranGoalKind.pages:
        _pages = g.amount;
      case QuranGoalKind.khatm:
        _days = g.amount;
      case QuranGoalKind.minutes:
        _minutes = g.amount;
    }
  }

  Future<void> _save() async {
    unawaited(HapticFeedback.mediumImpact());
    await saveGoal(
      ref.read(userDbProvider),
      kind: widget.kind,
      measure: _quran ? _measure.name : 'count',
      amount: !_quran
          ? 1
          : switch (_measure) {
              QuranGoalKind.pages => _pages,
              QuranGoalKind.khatm => _days,
              QuranGoalKind.minutes => _minutes,
            },
      per: !_quran || _measure != QuranGoalKind.pages ? GoalPer.day : _per,
      today: dayKey(dayOf(ref.read(clockProvider)())),
      position: _quran ? _start : null,
    );
    if (!mounted) return;
    final nav = Navigator.of(context, rootNavigator: true);
    context.pop();
    // The first goal set while signed out: it is only on this phone.
    unawaited(offerSyncOnce(nav.context, ref, SyncNudge.goals));
  }

  Future<void> _remove() async {
    final l = AppLocalizations.of(context);
    final quran = widget.kind == quranGoalKey;
    if (!await confirmDeleteGoal(
      context,
      quran ? l.onbPlanQuran : l.onbPlanHadith,
    )) {
      return;
    }
    await deleteGoalData(
      ref,
      kind: widget.kind,
      goal: quran ? Goal.readQuran : Goal.hadith,
    );
    if (mounted) context.pop();
  }

  Future<void> _pickStart() async {
    final l = AppLocalizations.of(context);
    final surahs = await ref.read(surahsProvider.future);
    if (!mounted) return;
    final surah = await showQuranSheet<int>(
      context: context,
      title: l.goalStartAt,
      builder: (context) => ListView.builder(
        itemCount: surahs.length,
        itemBuilder: (context, i) => ListTile(
          leading: Text('${i + 1}'),
          title: Text(surahs[i].nameTranslit),
          onTap: () => Navigator.of(context).pop(i + 1),
        ),
      ),
    );
    if (surah == null) return;
    final a = await ref.read(ayahAtProvider((surah, 1)).future);
    if (a == null) return;
    final page = await ref.read(mushafPageOfProvider(a.ayahId).future);
    if (page != null && mounted) setState(() => _start = page);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final goals = ref.watch(goalsProvider);
    final existing = goals.value?[widget.kind];
    if (!_loaded && goals.hasValue) _load(existing);
    final weekly = _measure == QuranGoalKind.pages;
    final week = weekly && _per == GoalPer.week;
    final (values, selected, unit, hint) = switch (_measure) {
      QuranGoalKind.pages => (
        dailyPageOptions,
        _pages,
        week ? l.goalPagesWeekUnit(_pages) : l.onbPagesUnit(_pages),
        finishEstimate(l, week ? _pages / 7 : _pages.toDouble()),
      ),
      QuranGoalKind.khatm => (
        khatmDayOptions,
        _days,
        l.onbKhatmUnit,
        l.onbKhatmPace(khatmPagesPerDay(_days)),
      ),
      QuranGoalKind.minutes => (
        dailyMinuteOptions,
        _minutes,
        l.onbTimeUnit,
        minutesEstimate(l, _minutes),
      ),
    };
    void pick(int v) => setState(() {
      switch (_measure) {
        case QuranGoalKind.pages:
          _pages = v;
        case QuranGoalKind.khatm:
          _days = v;
        case QuranGoalKind.minutes:
          _minutes = v;
      }
    });
    final surahs = ref.watch(surahsProvider).value;
    final startSurah = ref.watch(mushafTopAyahProvider(_start)).value?.surah;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(
          _quran ? l.goalQuran : l.goalHadith,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          if (_quran)
            SegmentedControl<QuranGoalKind>(
              segments: [
                (value: QuranGoalKind.pages, label: l.onbGoalKindPages),
                (value: QuranGoalKind.khatm, label: l.onbGoalKindKhatm),
                (value: QuranGoalKind.minutes, label: l.onbGoalKindTime),
              ],
              selected: _measure,
              onChanged: (m) => setState(() => _measure = m),
            ),
          const SizedBox(height: 8),
          // Hadith: no number, read daily.
          if (!_quran)
            Text(
              l.goalHadithDaily,
              style: t.text.displayM.copyWith(color: c.ink),
            )
          else
            // A day or a week is a second wheel beside the number.
            TimeWheel(
              key: ValueKey(_measure),
              values: values,
              selected: selected,
              unit: unit,
              hint: hint,
              semanticLabel: (v) => '$v $unit',
              onChanged: pick,
              units: !weekly
                  ? null
                  : [l.onbPagesUnit(_pages), l.goalPagesWeekUnit(_pages)],
              unitIndex: week ? 1 : 0,
              onUnitChanged: (i) =>
                  setState(() => _per = i == 0 ? GoalPer.day : GoalPer.week),
            ),
          if (_quran && surahs != null) ...[
            const SizedBox(height: 16),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(t.radius.card),
                onTap: _pickStart,
                child: Ink(
                  padding: const EdgeInsets.all(16),
                  decoration: ScreenTint.cardDecoration(context),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.goalStartAt,
                          style: t.text.labelL.copyWith(color: c.ink),
                        ),
                      ),
                      Text(
                        l.goalStartPage(
                          _start,
                          startSurah == null
                              ? ''
                              : surahs[startSurah - 1].nameTranslit,
                        ),
                        style: t.text.bodyM.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (existing != null) ...[
            const SizedBox(height: 20),
            GoalReminderChoice(goal: widget.kind),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          if (existing != null)
            TadabrButton(
              label: l.goalRemove,
              kind: TadabrButtonKind.secondary,
              icon: AppIcon.bin(color: c.ink, size: 20),
              onPressed: _remove,
            ),
          TadabrButton(
            label: l.goalSave,
            kind: TadabrButtonKind.gold,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

/// The way to the goals: which are on, opening Manage goals.
class _ManageGoals extends ConsumerWidget {
  const _ManageGoals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeGoalsProvider);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push('/routine/goals');
        },
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: ScreenTint.cardDecoration(context),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      l.goalsManage,
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                    Text(
                      active.isEmpty
                          ? l.goalNone
                          : [for (final g in active) goalName(l, g)]
                                .join(' · '),
                      style: t.text.bodyM.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
