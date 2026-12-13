import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../components/tadabr_button.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../onboarding_state.dart';
import '../widgets/confetti.dart';
import '../widgets/hold_to_commit.dart';
import '../widgets/onboarding_frame.dart';
import 'preferences.dart' show goalText, quranGoalLabel;

/// 09 Set your intention, with 09b (holding, water rising) and 09c (committed).
class IntentionScreen extends ConsumerStatefulWidget {
  const IntentionScreen({super.key});

  @override
  ConsumerState<IntentionScreen> createState() => _IntentionScreenState();
}

class _IntentionScreenState extends ConsumerState<IntentionScreen> {
  bool committed = false;

  Future<void> _onCommitted() async {
    final n = ref.read(onboardingProvider.notifier);
    n.update((a) => a.copyWith(intentionSet: true));
    setState(() => committed = true);
    // 09c "Your intention is set" shows just long enough to read (its own
    // entrance is 520 ms), then cross-fades into 10 All set.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) n.next();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final a = ref.watch(onboardingProvider);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 400);
    return AnimatedSwitcher(
      duration: duration,
      child: committed
          ? _Committed(key: const ValueKey('committed'), label: l.onbIntentSet)
          : ColoredBox(
              key: const ValueKey('holding'),
              color: c.bg,
              child: HoldToCommitScene(
                onCommitted: _onCommitted,
                builder:
                    (
                      context, {
                      required onWater,
                      required holding,
                      required button,
                    }) {
                      final ink = onWater ? c.onhero : c.ink;
                      final muted = onWater ? c.onhero : c.muted;
                      Widget card(String title, String? sub) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: onWater ? const Color(0x1AFFFFFF) : c.surface,
                          border: Border.all(
                            color: onWater ? const Color(0x29FFFFFF) : c.accent,
                            width: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(t.radius.card),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              'assets/onboarding/commitment_icon.svg',
                              width: 36,
                              height: 36,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: t.text.labelL.copyWith(color: ink),
                                  ),
                                  if (sub != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      sub,
                                      style: t.text.caption.copyWith(
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                      return SafeArea(
                        child: Column(
                          children: [
                            // Room for the flow's persistent top bar.
                            const SizedBox(height: OnboardingTopBar.height),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  t.space.xl,
                                  16,
                                  t.space.xl,
                                  24,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        l.onbIntentTitle,
                                        style: t.text.displayL.copyWith(
                                          color: ink,
                                        ),
                                      ),
                                    ),
                                    // What they chose, nothing more: only
                                    // the Quran goal's amount changes.
                                    for (final g in Goal.values)
                                      if (a.goals.contains(g)) ...[
                                        const SizedBox(height: 16),
                                        card(
                                          g == Goal.readQuran
                                              ? (a.quranGoal ==
                                                        QuranGoalKind.khatm
                                                    ? l.onbIntentKhatm(
                                                        a.khatmDays,
                                                      )
                                                    : quranGoalLabel(l, a))
                                              : goalText(l, g).$1,
                                          null,
                                        ),
                                      ],
                                    const SizedBox(height: 28),
                                    Center(child: button),
                                    const SizedBox(height: 10),
                                    Text(
                                      l.onbIntentCommit,
                                      textAlign: TextAlign.center,
                                      style: t.text.labelL.copyWith(color: ink),
                                    ),
                                    Text(
                                      holding
                                          ? l.onbIntentHolding
                                          : l.onbIntentHold,
                                      textAlign: TextAlign.center,
                                      style: t.text.caption.copyWith(
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
              ),
            ),
    );
  }
}

/// 09c: the screen is full of water. The hadith quote from the design is left
/// out until hadith text can come from the catalog.
class _Committed extends StatelessWidget {
  const _Committed({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return HeroBackground(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: t.color.gold, width: 6),
              ),
              // Same as the hold button, now full: gold ring, plain dark core.
              padding: const EdgeInsets.all(3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.color.hero1,
                ),
              ),
            ).enter(
              context,
              dy: 0,
              scaleFrom: 0.9,
              duration: const Duration(milliseconds: 400),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                label,
                style: t.text.displayXL.copyWith(color: t.color.onhero),
              ),
            ).enter(
              context,
              delay: const Duration(milliseconds: 120),
              dy: 12,
              duration: const Duration(milliseconds: 400),
            ),
          ],
        ),
      ),
    );
  }
}

/// 10 All set: the Niyyah badge and today's plan built from the chosen goals.
class AllSetScreen extends ConsumerWidget {
  const AllSetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final a = ref.watch(onboardingProvider);
    final plan = <({String title, String sub, bool done})>[
      for (final g in Goal.values)
        if (a.goals.contains(g))
          switch (g) {
            Goal.readQuran => (
              title: l.onbPlanQuran,
              sub: quranGoalLabel(l, a),
              done: false,
            ),
            Goal.adhkar => (
              title: l.onbPlanAdhkar,
              sub: l.onbRemindFajr,
              done: false,
            ),
            Goal.hadith => (
              title: l.onbPlanHadith,
              sub: l.onbPlanHadithSub,
              done: false,
            ),
            Goal.memorise => (
              title: l.onbPlanMemorise,
              sub: l.onbPlanMemoriseSub,
              done: false,
            ),
            Goal.sunnah => (
              title: l.onbPlanSunnah,
              sub: l.onbPlanSunnahSub,
              done: false,
            ),
          },
    ];
    final onHero = c.onhero;
    return HeroBackground(
      child: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      t.space.xl,
                      40,
                      t.space.xl,
                      16,
                    ),
                    child: Column(
                      children: [
                        // Figma Badge (Shape=Round, State=Earned) with Icon/niyyah, exported at 3x.
                        // The PNG includes the badge's shadow margin: 135 box, 120 badge.
                        Image.asset(
                          'assets/onboarding/niyyah_badge.png',
                          width: 135,
                          height: 135,
                          filterQuality: FilterQuality.medium,
                          semanticLabel: l.onbBadgeEarned,
                        ).enter(
                          context,
                          dy: 0,
                          scaleFrom: 0.85,
                          curve: Curves.easeOutBack,
                          duration: const Duration(milliseconds: 520),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: c.goldsoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            l.onbBadgeEarned,
                            style: t.text.labelM.copyWith(color: c.goldink),
                          ),
                        ).enter(
                          context,
                          delay: const Duration(milliseconds: 280),
                          duration: const Duration(milliseconds: 300),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l.onbAllSetTitle(a.name),
                          textAlign: TextAlign.center,
                          style: t.text.displayXL.copyWith(color: onHero),
                        ).enter(
                          context,
                          delay: const Duration(milliseconds: 350),
                          duration: const Duration(milliseconds: 300),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l.onbAllSetIntro,
                          textAlign: TextAlign.center,
                          style: t.text.bodyL.copyWith(
                            color: onHero.withValues(alpha: 0.85),
                          ),
                        ).enter(
                          context,
                          delay: const Duration(milliseconds: 420),
                          duration: const Duration(milliseconds: 300),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x1AFFFFFF),
                            border: Border.all(color: const Color(0x29FFFFFF)),
                            borderRadius: BorderRadius.circular(t.radius.card),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < plan.length; i++)
                                _PlanRowMotion(
                                  index: i,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    decoration: i == 0
                                        ? null
                                        : const BoxDecoration(
                                            border: Border(
                                              top: BorderSide(
                                                color: Color(0x1FFFFFFF),
                                              ),
                                            ),
                                          ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: plan[i].done ? c.gold : null,
                                            border: plan[i].done
                                                ? null
                                                : Border.all(
                                                    color: const Color(
                                                      0x73FFFFFF,
                                                    ),
                                                    width: 1.5,
                                                  ),
                                          ),
                                          child: plan[i].done
                                              ? SvgPicture.asset(
                                                  'assets/onboarding/plan_check.svg',
                                                  width: 14,
                                                  height: 14,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                plan[i].title,
                                                style: t.text.labelL.copyWith(
                                                  color: onHero,
                                                ),
                                              ),
                                              const SizedBox(height: 1),
                                              Text(
                                                plan[i].sub,
                                                style: t.text.caption.copyWith(
                                                  color: onHero.withValues(
                                                    alpha: 0.7,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ).enter(
                          context,
                          delay: const Duration(milliseconds: 490),
                          duration: const Duration(milliseconds: 300),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(t.space.xl, 12, t.space.xl, 34),
                  child: TadabrButton(
                    label: l.onbStartDay,
                    kind: TadabrButtonKind.onHero,
                    onPressed: () =>
                        ref.read(onboardingProvider.notifier).finish(),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: ConfettiBurst(
              colors: [
                c.gold,
                c.goldhi,
                c.onhero,
                c.accentsoft,
                const Color(0xFF9A6408),
                const Color(0xFF7B6FE0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Plan rows follow the card in, 70 ms apart.
class _PlanRowMotion extends StatelessWidget {
  const _PlanRowMotion({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => child.enter(
    context,
    delay: Duration(milliseconds: 560 + 70 * index),
    dy: 6,
    duration: const Duration(milliseconds: 300),
  );
}
