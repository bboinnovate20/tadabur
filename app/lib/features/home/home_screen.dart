import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_shell.dart' show tabBarLift;
import '../../app/debug/design_system_screen.dart';
import '../../app/router.dart' show homeScrollProvider;
import '../../app/theme_sheet.dart';
import '../../components/cookie_button.dart';
import '../../components/motion.dart';
import '../../components/screen_tint.dart';
import '../../data/sync/account.dart' show accountProvider;
import '../../data/sync/sync_api.dart' show syncConfigured;
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_sheet.dart';
import '../badges/celebrations.dart';
import '../cards/cards.dart';
import '../goals/goal_session.dart' show BeginReadingCard, firstReadingProvider;
import '../goals/goals.dart';
import '../goals/reminder_list.dart' show reminderText;
import '../goals/reminders.dart' show remindersProvider;
import '../lookback/lookback_screens.dart' show LookbackCard;
import '../onboarding/onboarding_state.dart';
import '../search/books_search.dart' show askHeroTag, booksSearchProvider;
import '../search/search_screen.dart' show SearchPill;
import 'home_state.dart';
import 'routine_done.dart';
import 'widgets/notifications_card.dart';
import 'widgets/prayer_card.dart';
import 'widgets/ramadan_card.dart';

/// Space the floating tab bar takes at the bottom, above the system bar.
const homeTabBarSpace = 70.0 + tabBarLift + 24;

/// The Home tab: greeting, prayer times, features, today's routines and the
/// streak.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Keeps the countdown, prayer states and the day current.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
    // Just after onboarding: offer to sign in, once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) offerSignInOnce(context, ref);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final pad = MediaQuery.viewPaddingOf(context);
    const gutter = EdgeInsets.symmetric(horizontal: _gutter);
    final sections = <Widget>[
      Padding(
        padding: gutter,
        child: PrayerCard(now: now),
      ),
      // Ramadan: the days until it (Rajab, Shaban), then the month itself.
      if (ramadanSeason(now) != null)
        Padding(
          padding: gutter,
          child: RamadanCard(now: now),
        ),
      // Icon row (Memorise, Duas, Qibla, Tasbih…) hidden for now.
      // const _Features(),
      // The first reading, until it has begun (onboarding no longer has it).
      if (ref.watch(goalsProvider).value?[quranGoalKey] != null &&
          !ref.watch(firstReadingProvider))
        const Padding(padding: gutter, child: BeginReadingCard()),
      // Reminders set, notifications blocked: ask to turn them on.
      const Padding(padding: gutter, child: NotificationsCard()),
      Padding(
        padding: gutter,
        child: _Today(now: now),
      ),
      Padding(
        padding: gutter,
        child: _StreakCard(now: now),
      ),
      const Padding(padding: gutter, child: LookbackCard()),
    ];
    return _HomeBackground(
      child: Stack(
        children: [
          // Habit completed, and badges earned: shown while Home is on top.
          const Celebrations(),
          CustomScrollView(
            // Scrolled to the top when the Home tab is tapped again.
            controller: ref.watch(homeScrollProvider),
            slivers: [
              // The greeting and date stay at the top while the rest scrolls.
              SliverPersistentHeader(
                pinned: true,
                delegate: _HeaderDelegate(
                  now: now,
                  top: pad.top,
                  textScale: MediaQuery.textScalerOf(context).scale(1),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.only(
                  top: 4,
                  // Clear of the Ask pill and Memorise, so the last card
                  // scrolls up above them.
                  bottom: pad.bottom + homeTabBarSpace + 72,
                ),
                sliver: SliverList.list(
                  children: [
                    for (var i = 0; i < sections.length; i++)
                      Padding(
                        padding: EdgeInsets.only(top: i == 0 ? 0 : 28),
                        child: sections[i].enter(
                          context,
                          delay: Duration(milliseconds: 40 * (i + 1)),
                          duration: const Duration(milliseconds: 360),
                          dy: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          // Ask the books (Qaf), above the tab bar beside Memorise.
          if (ref.watch(booksSearchProvider) != null)
            Positioned(
              left: _gutter,
              right: _gutter + 64 + 12,
              bottom: pad.bottom + homeTabBarSpace - 12,
              child: SearchPill(
                hint: AppLocalizations.of(context).askHint,
                route: '/ask',
                heroTag: askHeroTag,
                ai: true,
              ),
            ),
          // Memorise, always a tap away.
          Positioned(
            right: _gutter,
            bottom: pad.bottom + homeTabBarSpace - 12,
            child: const _MemoriseButton(),
          ),
        ],
      ),
    );
  }
}

/// Home's side padding: tighter than the app gutter (24) so cards get room.
const _gutter = 16.0;

/// Floating button on Home that opens Memorise.
class _MemoriseButton extends StatelessWidget {
  const _MemoriseButton();

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    final l = AppLocalizations.of(context);
    return CookieButton(
      tooltip: l.homeMemorise,
      onTap: () => context.push('/memorise'),
      // Figma `icon/brain-icon`, tinted to the button's icon colour.
      child: Image.asset(
        'assets/icons/brain_memory.png',
        width: 30,
        height: 30,
        color: c.onaccent,
      ),
    );
  }
}

/// Home's background: the shared screen tint (solid, light and dark).
class _HomeBackground extends StatelessWidget {
  const _HomeBackground({required this.child});
  final Widget child;

  static Color of(BuildContext context) => ScreenTint.bg(context);
  static Color lineOf(BuildContext context) => ScreenTint.line(context);

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: of(context), child: child);
}

/// The pinned header: open (date above a large greeting) at the top, and a
/// compact frosted bar (one line) once the page scrolls under it.
class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({
    required this.now,
    required this.top,
    required this.textScale,
  });
  final DateTime now;
  final double top;

  /// Heights follow the text size: date (18) and one greeting line (34)
  /// open; date and one smaller line (24) compact.
  final double textScale;

  @override
  double get maxExtent => top + 24 + 54 * textScale;
  @override
  double get minExtent => top + 26 + 42 * textScale;

  @override
  bool shouldRebuild(_HeaderDelegate oldDelegate) =>
      oldDelegate.now != now ||
      oldDelegate.top != top ||
      oldDelegate.textScale != textScale;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final t = context.tokens;
    final k = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18 * k, sigmaY: 18 * k),
        child: Container(
          decoration: BoxDecoration(
            color: _HomeBackground.of(context).withValues(alpha: 0.82 * k),
            border: Border(
              bottom: BorderSide(color: t.color.line.withValues(alpha: k)),
            ),
          ),
          padding: EdgeInsets.fromLTRB(_gutter, top + 12 - 4 * k, _gutter, 8),
          alignment: Alignment.topLeft,
          child: _Header(now: now, collapse: k),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.now, this.collapse = 0});
  final DateTime now;

  /// 0 = open (large greeting on two lines), 1 = compact (one line).
  final double collapse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final name = ref.watch(onboardingProvider.select((a) => a.name.trim()));
    final locale = Localizations.localeOf(context).toString();
    final hijri = HijriCalendar.fromDate(now);
    final date = l.homeDate(
      DateFormat('EEEE d MMMM', locale).format(now),
      l.hijriDate(hijri.hDay, 'm${hijri.hMonth}'),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: t.space.m,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: t.space.xs,
            children: [
              Text(
                date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.text.caption.copyWith(color: c.muted),
              ),
              // Always one line: scales down to fit narrow screens and long
              // names instead of wrapping.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  name.isEmpty ? l.homeGreetingNoName : l.homeGreeting(name),
                  maxLines: 1,
                  softWrap: false,
                  style: t.text.displayL.copyWith(
                    color: c.ink,
                    fontSize: 28 - 8 * collapse,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Sign in (or the account, once signed in): goals and bookmarks kept
        // on any phone.
        if (syncConfigured)
          IconButton(
            tooltip: ref.watch(accountProvider).signedIn
                ? l.accountTitle
                : l.accountSignIn,
            onPressed: () => showAccountSheet(context, ref),
            icon: Icon(
              ref.watch(accountProvider).signedIn
                  ? Icons.account_circle_rounded
                  : Icons.account_circle_outlined,
              color: c.ink,
              size: 26 - 4 * collapse,
            ),
          ),
        GestureDetector(
          // Debug builds keep the design system screen one long-press away.
          onLongPress: kDebugMode
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DesignSystemScreen(),
                  ),
                )
              : null,
          child: IconButton(
            tooltip: l.themeTitle,
            onPressed: () => showThemeSheet(context),
            icon: Icon(
              Icons.palette_outlined,
              color: c.ink,
              size: 26 - 4 * collapse,
            ),
          ),
        ),
      ],
    );
  }
}

// ignore: unused_element
class _Features extends StatelessWidget {
  const _Features();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final items = [
      ('memorise', l.homeMemorise),
      ('duas', l.homeDuas),
      ('qibla', l.homeQibla),
      ('tasbih', l.homeTasbih),
      ('journal', l.homeNotes),
      ('prayer_times', l.homePrayerTimes),
      ('tab_community', l.tabCommunity),
    ];
    const fade = _gutter;
    return ShaderMask(
      // Fades the end edge so the row reads as scrollable.
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        colors: const [Colors.black, Colors.black, Colors.transparent],
        stops: [0, 1 - fade / rect.width, 1],
      ).createShader(rect),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            for (final (icon, label) in items)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: switch (icon) {
                  'memorise' => () => context.push('/memorise'),
                  'tab_community' => () => context.push('/community'),
                  _ => null,
                },
                child: SizedBox(
                  width: 70,
                  child: Column(
                    spacing: t.space.s,
                    children: [
                      Image.asset(
                        'assets/home/$icon.png',
                        width: 50,
                        height: 50,
                        excludeFromSemantics: true,
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: t.text.labelM.copyWith(color: t.color.ink),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One routine on Home, built from an onboarding goal.
typedef _Routine = ({
  Goal? goal,
  int? card,
  String title,
  String? when,
  String? meta,
});

/// Home shows at most this many routines; "View all" opens the rest.
const homeRoutineLimit = 4;

class _Today extends ConsumerWidget {
  const _Today({required this.now, this.all = false});
  final DateTime now;

  /// Every routine (the "View all" screen) instead of Home's first few.
  final bool all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final a = ref.watch(onboardingProvider);
    final today = dayOf(now);
    final done = ref.watch(activityProvider)[dayKey(today)] ?? const {};
    final goals = ref.watch(goalsProvider).value ?? const {};
    final progress = ref.watch(goalProgressProvider);
    final khatm = ref.watch(khatmPagesProvider).value ?? 0;
    final missed = ref.watch(quranMissedProvider).value ?? 0;
    final reminders = ref.watch(remindersProvider).value ?? const {};
    String? goalMeta(String kind) {
      final g = goals[kind];
      final p = progress[kind];
      if (g == null || p == null) return null;
      // Reading past the target pays off missed pages: it shows as met.
      final done = p.done.clamp(0, p.target);
      final text = !g.isQuran
          ? l.homeHadithCount(done, p.target)
          : switch (g.quranMeasure) {
              QuranGoalKind.pages => l.homeQuranPages(done, p.target),
              QuranGoalKind.minutes => l.homeQuranMinutes(done, p.target),
              QuranGoalKind.khatm => l.homeQuranKhatm(
                done,
                p.target,
                (100 * khatm / mushafPages).floor(),
              ),
            };
      final shown = g.period == GoalPer.week ? l.homeThisWeek(text) : text;
      return g.isQuran && missed > 0
          ? '$shown | ${l.goalMissedPages(missed)}'
          : shown;
    }

    /// Goal routines are done when the period's target is met, or ticked.
    bool isDone(_Routine r) {
      if (r.card case final card?) {
        final p = progress[cardGoalKey(card)];
        return p != null && p.done >= p.target;
      }
      final g = r.goal!;
      final kind = switch (g) {
        Goal.readQuran => quranGoalKey,
        Goal.hadith => hadithGoalKey,
        _ => null,
      };
      final p = progress[kind];
      return done.contains(g) || (p != null && p.done >= p.target);
    }

    // The Quran and hadith routines follow the person's goals; the rest
    // follow onboarding.
    final shown = {
      for (final g in Goal.values)
        if (switch (g) {
          Goal.readQuran => goals.containsKey(quranGoalKey),
          Goal.hadith => goals.containsKey(hadithGoalKey),
          // Adhkar are the person's own dua cards, shown below (7 Dec 2026).
          Goal.adhkar => false,
          _ => a.goals.contains(g),
        })
          g,
    };
    final routines = <_Routine>[
      for (final g in shown)
        switch (g) {
          Goal.readQuran => (
            goal: g,
            card: null,
            title: l.onbPlanQuran,
            when: null,
            meta: goalMeta(quranGoalKey),
          ),
          Goal.adhkar => (
            goal: g,
            card: null,
            title: l.onbPlanAdhkar,
            when: l.onbRemindFajr,
            meta: null,
          ),
          Goal.hadith => (
            goal: g,
            card: null,
            title: l.onbPlanHadith,
            when: null,
            meta: goalMeta(hadithGoalKey),
          ),
          Goal.memorise => (
            goal: g,
            card: null,
            title: l.onbPlanMemorise,
            when: null,
            meta: null,
          ),
          Goal.sunnah => (
            goal: g,
            card: null,
            title: l.onbPlanSunnah,
            when: l.onbPlanSunnahSub,
            meta: null,
          ),
        },
      // Dua card routines on their days, after the rest.
      for (final card in ref.watch(cardsProvider).value ?? const <DuaCard>[])
        if (goals[cardGoalKey(card.id)] case final g?
            when routineIsOn(g.weekdays, today))
          (
            goal: null,
            card: card.id,
            title: card.name,
            when: _when(context, reminders[cardGoalKey(card.id)]),
            meta: null,
          ),
    ];
    if (routines.isEmpty) return const SizedBox.shrink();
    final doneCount = routines.where(isDone).length;
    final next = routines.where((r) => !isDone(r)).firstOrNull;
    final share = doneCount / routines.length;
    Widget tile(int i) {
      final r = routines[i];
      return _RoutineTile(
        routine: r,
        done: isDone(r),
        isNext: r == next,
        onToggle: () {
          HapticFeedback.selectionClick();
          if (r.card case final card?) {
            setCardDone(ref.read(userDbProvider), card, today, !isDone(r));
            return;
          }
          // A hadith goal counts one hadith per tap.
          if (r.goal == Goal.hadith) {
            ref.read(hadithTapProvider)();
            return;
          }
          ref.read(activityProvider.notifier).toggle(today, r.goal!);
        },
        onOpen: switch (r.card != null
            ? '/cards/${r.card}/do'
            : _destination(r.goal!)) {
          final path? when r.card != null => () {
            HapticFeedback.selectionClick();
            context.push(path);
          },
          final path? => () {
            HapticFeedback.selectionClick();
            ref
                .read(openedRoutineProvider.notifier)
                .open(r.goal!, from: all ? '/today' : '/home');
            if (path == '/memorise' || path == '/goal/quran') {
              context.push(path);
            } else {
              context.go(path);
            }
          },
          null => null,
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: t.space.m,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                l.homeToday,
                style: t.text.displayM.copyWith(color: c.ink),
              ),
            ),
            Text(
              l.homeDoneCount(doneCount, routines.length),
              style: t.text.labelM.copyWith(color: c.muted),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: SizedBox(
                  height: 6,
                  child: ColoredBox(
                    color: t.brightness == Brightness.dark
                        ? _HomeBackground.lineOf(context)
                        : c.accentsoft,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: share),
                      duration: const Duration(milliseconds: 420),
                      curve: easeOutStrong,
                      builder: (_, v, _) => FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: v,
                        heightFactor: 1,
                        child: ColoredBox(color: c.accent),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // One tile a row.
        for (var i = 0; i < routines.length; i++)
          if (all || i < homeRoutineLimit) tile(i),
        if (!all && routines.length > homeRoutineLimit)
          Center(
            child: TextButton(
              onPressed: () => context.push('/today'),
              child: Text(l.viewAll),
            ),
          ),
      ],
    );
  }
}

/// A goal's own reminder times in words, or null when it follows the
/// general times.
String? _when(BuildContext context, List<GoalReminder>? own) =>
    own == null || own.isEmpty
    ? null
    : [for (final r in own) reminderText(context, r)].join(' · ');

/// Where a routine is done in the app; null while its section isn't built.
String? _destination(Goal g) => switch (g) {
  Goal.readQuran => '/goal/quran',
  Goal.hadith => '/hadith',
  Goal.memorise => '/memorise',
  Goal.adhkar || Goal.sunnah => null,
};

/// A routine in Today, in the style of the Routine tab's Dua cards: gold, with
/// eight-point stars in its corner. Done keeps the gold and fills the circle.
/// The circle marks it done; the tile opens its section (when there is one).
class _RoutineTile extends StatelessWidget {
  const _RoutineTile({
    required this.routine,
    required this.done,
    required this.isNext,
    required this.onToggle,
    this.onOpen,
  });

  final _Routine routine;
  final bool done, isNext;
  final VoidCallback onToggle;
  final VoidCallback? onOpen;

  static const _ink = Color(0xFF1C1A33);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    const ease = Duration(milliseconds: 260);
    final soft = _ink.withValues(alpha: 0.7);
    final radius = BorderRadius.circular(20);
    return Semantics(
      checked: done,
      button: true,
      child: AnimatedContainer(
        duration: ease,
        curve: easeOutStrong,
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.goldhi, c.gold],
          ),
          boxShadow: [
            if (isNext)
              BoxShadow(
                color: c.gold.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen ?? onToggle,
            child: Stack(
              children: [
                PositionedDirectional(
                  end: -6,
                  top: 0,
                  bottom: 0,
                  child: SvgPicture.asset(
                    'assets/patterns/star.svg',
                    width: 72,
                    colorFilter: ColorFilter.mode(
                      Colors.white.withValues(alpha: 0.35),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 64, 4),
                  child: Row(
                    children: [
                      // Its own tap target (48 px): marks without opening.
                      GestureDetector(
                        key: ValueKey('mark ${routine.title}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onToggle,
                        child: Padding(
                          padding: const EdgeInsets.all(9),
                          child: AnimatedContainer(
                            duration: ease,
                            curve: easeOutStrong,
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: done
                                  ? _ink
                                  : Colors.white.withValues(alpha: 0.45),
                            ),
                            child: AnimatedSwitcher(
                              duration: ease,
                              transitionBuilder: (child, a) => ScaleTransition(
                                scale: Tween(begin: 0.5, end: 1.0).animate(a),
                                child: FadeTransition(opacity: a, child: child),
                              ),
                              child: done
                                  ? Icon(
                                      Icons.check_rounded,
                                      key: const ValueKey(true),
                                      size: 18,
                                      color: c.goldhi,
                                    )
                                  : const SizedBox.shrink(key: ValueKey(false)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 2,
                          children: [
                            if (routine.when case final w?)
                              Text(
                                w.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.text.overline.copyWith(color: soft),
                              ),
                            // Done: struck through, like a list ticked off.
                            AnimatedDefaultTextStyle(
                              duration: ease,
                              style: t.text.labelL.copyWith(
                                color: done ? soft : _ink,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: soft,
                                decorationThickness: 2,
                              ),
                              child: Text(
                                routine.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (routine.meta case final meta?)
                              Text(
                                meta,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: t.text.caption.copyWith(color: soft),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Every routine for today ("View all" under Home's Today).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    backgroundColor: ScreenTint.bg(context),
    appBar: AppBar(backgroundColor: ScreenTint.bg(context)),
    body: ListView(
      padding: EdgeInsets.fromLTRB(
        _gutter,
        0,
        _gutter,
        MediaQuery.viewPaddingOf(context).bottom + 24,
      ),
      children: [_Today(now: ref.watch(clockProvider)(), all: true)],
    ),
  );
}

class _StreakCard extends ConsumerWidget {
  const _StreakCard({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final activity = ref.watch(activityProvider);
    final active = {
      for (final MapEntry(:key, :value) in activity.entries)
        if (value.isNotEmpty) key,
      ...?ref.watch(cardDaysProvider).value,
    };
    final today = dayOf(now);
    final streak = streakOf(active.map(DateTime.parse), today);
    // This week, Monday first.
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final week = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: t.space.m,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                // A light badge in both modes, so the lantern stands out.
                decoration: BoxDecoration(
                  color: t.brightness == Brightness.dark
                      ? const Color(0xFFF6EFD9)
                      : c.goldsoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.gold.withValues(alpha: 0.6)),
                ),
                child: Image.asset(
                  'assets/home/streak.png',
                  width: 34,
                  height: 34,
                  excludeFromSemantics: true,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      l.homeStreak(streak.days),
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                    if (streak.total > 0)
                      Text(
                        l.homeStreakTotal(streak.total),
                        style: t.text.caption.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final d in week)
                _Day(
                  label: DateFormat.E(locale).format(d).characters.first,
                  done: active.contains(dayKey(d)),
                  isToday: d == today,
                  future: d.isAfter(today),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.label,
    required this.done,
    required this.isToday,
    required this.future,
  });

  final String label;
  final bool done, isToday, future;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Column(
      spacing: 6,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: easeOutStrong,
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? c.gold : Colors.transparent,
            border: done
                ? null
                : Border.all(
                    color: isToday
                        ? c.accent
                        : _HomeBackground.lineOf(context)
                              .withValues(alpha: future ? 0.6 : 1),
                    width: isToday ? 2 : 1.5,
                  ),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 16, color: c.surface)
              : null,
        ),
        Text(
          label,
          style: (isToday ? t.text.labelM : t.text.caption).copyWith(
            color: isToday ? c.accent : c.muted,
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: ScreenTint.cardDecoration(context),
    child: child,
  );
}
