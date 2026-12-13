import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import 'onboarding_state.dart';
import 'screens/intention_and_all_set.dart';
import 'screens/preferences.dart';
import 'screens/progress.dart';
import 'screens/task_reminders_together.dart';
import 'screens/welcome_and_name.dart';
import 'widgets/onboarding_frame.dart';

/// Onboarding, 01 Welcome to 10 All set. The current step is saved, so the app
/// reopens where the person left off. The system back button steps back.
///
/// Steps move on a shared horizontal axis: going forward the new step slides
/// in from the right, going back from the left; the old step fades out.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  static const _hero = {OnboardingStep.welcome, OnboardingStep.allSet};
  static const _skippable = {
    OnboardingStep.nameMeaning,
    OnboardingStep.level,
    OnboardingStep.goals,
    OnboardingStep.dailyTime,
    OnboardingStep.firstTask,
    OnboardingStep.reminders,
    OnboardingStep.together,
  };
  late OnboardingStep _shown = ref.read(onboardingProvider).step;
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    // Decode the onboarding vectors up front, so a new step's first frame
    // doesn't hitch while they load.
    for (final name in _svgs) {
      final loader = SvgAssetLoader('assets/onboarding/$name.svg');
      svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    }
  }

  static const _svgs = [
    'arc_track',
    'avatars',
    'back',
    'check',
    'commitment_icon',
    'guide_avatar',
    'logo_tadabr',
    'option_icon',
    'option_icon_selected',
    'plan_check',
    'play',
    'star_chip',
    'star_gold_16',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      const AssetImage('assets/onboarding/niyyah_badge.png'),
      context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(onboardingProvider.select((a) => a.step));
    if (step != _shown) {
      _forward = step.index > _shown.index;
      _shown = step;
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final screen = switch (step) {
      OnboardingStep.welcome => const WelcomeScreen(),
      OnboardingStep.name => const NameScreen(),
      OnboardingStep.nameMeaning => const NameMeaningScreen(),
      OnboardingStep.level => const LevelScreen(),
      OnboardingStep.goals => const GoalsScreen(),
      OnboardingStep.dailyTime => const DailyTimeScreen(),
      OnboardingStep.firstTask => const FirstTaskScreen(),
      OnboardingStep.reminders => const RemindersScreen(),
      OnboardingStep.together => const TogetherScreen(),
      OnboardingStep.intention => const IntentionScreen(),
      OnboardingStep.allSet => const AllSetScreen(),
    };
    final current = ValueKey(step);
    final notifier = ref.read(onboardingProvider.notifier);
    final committed = ref.watch(
      onboardingProvider.select((a) => a.intentionSet),
    );
    // Hidden on the purple hero screens and once the intention is set (09c).
    final showBar =
        !_hero.contains(step) &&
        !(step == OnboardingStep.intention && committed);
    final dark =
        _hero.contains(step) || Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: PopScope(
        canPop: step == OnboardingStep.welcome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) ref.read(onboardingProvider.notifier).back();
        },
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              AnimatedSwitcher(
                duration: Duration(milliseconds: reduceMotion ? 150 : 420),
                // Each child gets the raw 0→1 animation; the curves live in
                // _SharedAxis so the old and new screens are timed separately.
                switchInCurve: Curves.linear,
                switchOutCurve: Curves.linear,
                transitionBuilder: (child, animation) => reduceMotion
                    ? FadeTransition(opacity: animation, child: child)
                    : _SharedAxis(
                        animation: animation,
                        incoming: child.key == current,
                        forward: _forward,
                        child: child,
                      ),
                child: KeyedSubtree(key: current, child: screen),
              ),
              // One persistent top bar for the whole flow: screens change
              // underneath it and only the fill moves.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: SafeArea(
                  bottom: false,
                  child: AnimatedOpacity(
                    opacity: showBar ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    child: IgnorePointer(
                      ignoring: !showBar,
                      child: OnboardingTopBar(
                        progress: progressOf(step),
                        onBack: notifier.back,
                        onSkip: _skippable.contains(step)
                            ? notifier.next
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared-axis transition between steps. The old screen fades out quickly
/// while drifting 30 px backwards; then the new one fades in, gliding 30 px
/// from the direction of travel. They never overlap at full strength.
class _SharedAxis extends StatelessWidget {
  const _SharedAxis({
    required this.animation,
    required this.incoming,
    required this.forward,
    required this.child,
  });

  final Animation<double> animation;
  final bool incoming, forward;
  final Widget child;

  static const _distance = 30.0;

  @override
  Widget build(BuildContext context) {
    final dir = forward ? 1.0 : -1.0;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final v = animation.value;
        final double opacity, dx;
        if (incoming) {
          // Waits for the old screen to clear, then eases in over ~60%.
          final t = easeOutStrong.transform(
            ((v - 0.35) / 0.65).clamp(0.0, 1.0),
          );
          opacity = t;
          dx = dir * _distance * (1 - t);
        } else {
          // The outgoing animation runs 1 → 0; gone by the 35% mark.
          final t = Curves.easeIn.transform(((1 - v) / 0.35).clamp(0.0, 1.0));
          opacity = 1 - t;
          dx = -dir * _distance * Curves.easeOut.transform(1 - v);
        }
        return IgnorePointer(
          ignoring: !incoming,
          child: Opacity(
            opacity: opacity,
            child: Transform.translate(offset: Offset(dx, 0), child: child),
          ),
        );
      },
    );
  }
}
