import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/profile_widgets.dart' show ShareChip;
import '../profile/stats.dart' show streaksProvider, totalsProvider;
import 'badge_celebration.dart' show stageBottom, stageTop;
import 'badges.dart';

const _gold = Color(0xFFE2C06B);
const _lilac = Color(0xFFA99DFF);
const _onStage = Color(0xFFF3F0FF);
const _muted = Color(0xFFB7B0D9);
const _card = Color(0x14FFFFFF);

/// Figma "12 Badges": the badges on a stage, swiped through (opening on the
/// newest), then Streak, Achievements and Ramadan. Locked badges are grey
/// with how they are earned. Tapping one brings it to the stage; tapping an
/// earned one there, or Share, opens its share card.
class BadgesScreen extends ConsumerStatefulWidget {
  const BadgesScreen({super.key});

  @override
  ConsumerState<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends ConsumerState<BadgesScreen> {
  late final PageController _pages;
  late int _at;

  /// Badges shown on the stage: no longer new once the screen closes.
  final _viewed = <BadgeId>{};
  late final BadgesNotifier _badges;

  @override
  void initState() {
    super.initState();
    _badges = ref.read(badgesProvider.notifier);
    final earned = ref.read(badgesProvider).earned;
    final newest = earned.entries.isEmpty
        ? null
        : earned.entries
              .reduce((a, b) => a.value.compareTo(b.value) >= 0 ? a : b)
              .key;
    _at = newest?.index ?? 0;
    _pages = PageController(initialPage: _at, viewportFraction: 0.42);
    _viewed.add(BadgeId.values[_at]);
  }

  @override
  void dispose() {
    final viewed = {..._viewed};
    final badges = _badges;
    unawaited(Future.microtask(() => viewed.forEach(badges.seen)));
    _pages.dispose();
    super.dispose();
  }

  void _show(BadgeId b) {
    unawaited(HapticFeedback.selectionClick());
    unawaited(
      _pages.animateToPage(
        b.index,
        duration: MediaQuery.disableAnimationsOf(context)
            ? const Duration(milliseconds: 1)
            : const Duration(milliseconds: 420),
        curve: easeOutStrong,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final state = ref.watch(badgesProvider);
    final best = ref.watch(streaksProvider).best;
    final habits = ref.watch(habitsDoneProvider);
    final hadith = ref.watch(totalsProvider).hadith;
    int progress(BadgeId b) => b.days != null
        ? best
        : b.habits
        ? habits
        : hadith;
    final locale = Localizations.localeOf(context).toString();
    String date(String day) =>
        DateFormat.MMMd(locale).format(DateTime.parse(day));
    final at = BadgeId.values[_at];
    final atDay = state.earned[at];

    Widget tile(BadgeId b, double size) {
      final day = state.earned[b];
      final target = b.days;
      return GestureDetector(
        onTap: () => _show(b),
        child: Semantics(
          button: true,
          label: b.title(l),
          child: Column(
            spacing: 4,
            children: [
              Opacity(
                opacity: day == null ? 0.45 : 1,
                child: Image.asset(
                  b.image(earned: day != null),
                  width: size,
                  height: size,
                  excludeFromSemantics: true,
                ),
              ),
              Text(
                b.title(l),
                textAlign: TextAlign.center,
                style: t.text.labelM.copyWith(
                  color: day == null ? _muted : _onStage,
                ),
              ),
              if (day != null)
                Text(
                  '✓ ${date(day)}',
                  style: t.text.caption.copyWith(color: _gold),
                )
              else if (target ?? b.count case final goal?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: (progress(b) / goal).clamp(0, 1),
                      minHeight: 4,
                      color: _gold,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                )
              else
                Text(
                  b.how(l),
                  textAlign: TextAlign.center,
                  style: t.text.caption.copyWith(color: _muted),
                ),
            ],
          ),
        ),
      );
    }

    Widget section(BadgeGroup g, String title, String trailing) {
      final list = [
        for (final b in BadgeId.values)
          if (b.group == g) b,
      ];
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: t.text.labelL.copyWith(color: _onStage),
                  ),
                ),
                Text(trailing, style: t.text.caption.copyWith(color: _muted)),
              ],
            ),
            if (g == BadgeGroup.streak)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final b in list) Expanded(child: tile(b, 60))],
              )
            else
              LayoutBuilder(
                builder: (context, box) => Wrap(
                  runSpacing: 18,
                  children: [
                    for (final b in list)
                      SizedBox(width: box.maxWidth / 3, child: tile(b, 64)),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    int earnedIn(BadgeGroup g) =>
        state.earned.keys.where((b) => b.group == g).length;
    int countOf(BadgeGroup g) =>
        BadgeId.values.where((b) => b.group == g).length;

    return Scaffold(
      backgroundColor: stageBottom,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: _onStage,
        centerTitle: true,
        title: Text(
          l.badgesTitle,
          style: t.text.labelL.copyWith(color: _onStage),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          // The stage.
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.viewPaddingOf(context).top + kToolbarHeight,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [stageTop, stageBottom],
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 250,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // The pedestal under the centre badge.
                      Positioned(
                        bottom: 18,
                        child: Container(
                          width: 190,
                          height: 34,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(
                              Radius.elliptical(95, 17),
                            ),
                            gradient: RadialGradient(
                              colors: [
                                _lilac.withValues(alpha: 0.35),
                                _lilac.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      PageView.builder(
                        controller: _pages,
                        itemCount: BadgeId.values.length,
                        onPageChanged: (i) {
                          unawaited(HapticFeedback.selectionClick());
                          setState(() => _at = i);
                          _viewed.add(BadgeId.values[i]);
                        },
                        itemBuilder: (context, i) {
                          final b = BadgeId.values[i];
                          final on = state.earned.containsKey(b);
                          return AnimatedBuilder(
                            animation: _pages,
                            builder: (context, child) {
                              final page =
                                  _pages.hasClients &&
                                      _pages.position.haveDimensions
                                  ? _pages.page ?? _at.toDouble()
                                  : _at.toDouble();
                              final d = (page - i).abs().clamp(0.0, 1.0);
                              return Transform.scale(
                                scale: 1 - d * 0.42,
                                child: Opacity(
                                  opacity: 1 - d * 0.55,
                                  child: child,
                                ),
                              );
                            },
                            child: GestureDetector(
                              // The badge on the stage, once earned, shares.
                              onTap: () => switch (state.earned[b]) {
                                final day? when i == _at => shareBadge(
                                  context,
                                  b,
                                  day,
                                ),
                                _ => _show(b),
                              },
                              child: Opacity(
                                opacity: on ? 1 : 0.5,
                                child: Image.asset(
                                  b.image(earned: on),
                                  width: 190,
                                  height: 190,
                                  semanticLabel: b.title(l),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (state.fresh.contains(at))
                  Text(
                    l.badgeNew,
                    style: t.text.caption.copyWith(color: _lilac),
                  ),
                Text(
                  at.title(l),
                  style: const TextStyle(
                    fontFamily: 'DM Serif Display',
                    fontSize: 30,
                    color: _onStage,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  atDay == null
                      ? at.how(l)
                      : l.badgeEarnedOn(
                          DateFormat.yMMMd(locale)
                              .format(DateTime.parse(atDay)),
                        ),
                  style: t.text.bodyM.copyWith(color: _muted),
                ),
                if (atDay != null) ...[
                  const SizedBox(height: 12),
                  ShareChip(
                    label: l.readerShare,
                    onTap: () => shareBadge(context, at, atDay),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: t.space.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                for (final g in BadgeGroup.values)
                  section(
                    g,
                    switch (g) {
                      BadgeGroup.streak => l.progressStreak,
                      BadgeGroup.milestone => l.badgeMilestones,
                      BadgeGroup.quran => l.badgeQuranGroup,
                      BadgeGroup.achievement => l.badgeAchievements,
                      BadgeGroup.ramadan => l.badgeRamadan,
                    },
                    g == BadgeGroup.ramadan
                        ? l.badgeOpensInRamadan
                        : l.badgeCount(earnedIn(g), countOf(g)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
