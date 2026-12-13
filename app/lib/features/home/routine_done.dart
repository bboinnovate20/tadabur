import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../components/motion.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart' show Goal;
import 'home_screen.dart' show homeTabBarSpace;
import 'home_state.dart';

/// The routine opened from Home's Today list, until it is marked done or the
/// person goes back to Home. Only then is the floating "Done" shown.
class OpenedRoutine extends Notifier<Goal?> {
  /// Where it was opened: Home or the Today screen. Done returns there.
  String from = '/home';

  @override
  Goal? build() => null;

  void open(Goal goal, {required String from}) {
    this.from = from;
    state = goal;
  }

  void clear() => state = null;
}

final openedRoutineProvider = NotifierProvider<OpenedRoutine, Goal?>(
  OpenedRoutine.new,
);

/// A book's chapter or one hadith, where the hadith themselves are read.
final _hadithPage = RegExp(r'^/hadith/(book/[^/]+|one)/[^/]+');

/// Floating "Done" over every screen after a routine is opened from Today.
/// Tapping it marks the routine done for today.
class RoutineDoneButton extends ConsumerWidget {
  const RoutineDoneButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(openedRoutineProvider);
    final router = ref.watch(routerProvider);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        // The top route, pushed ones included (a push doesn't change the URI).
        final config = router.routerDelegate.currentConfiguration;
        final path = config.lastOrNull?.matchedLocation ?? config.uri.path;
        final onHome =
            path == '/home' ||
            path == '/today' ||
            path.startsWith('/onboarding');
        if (onHome && goal != null) {
          // Back on Home without tapping Done: forget it.
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => ref.read(openedRoutineProvider.notifier).clear(),
          );
        }
        // Routine mode has its own Done beside its progress: not a second one.
        // Hadith: only once a hadith itself is open, not the books list.
        final reading = goal != Goal.hadith || _hadithPage.hasMatch(path);
        final show =
            goal != null && !onHome && path != '/goal/quran' && reading;
        final pad = MediaQuery.viewPaddingOf(context).bottom;
        final bottom = switch (path) {
          '/quran' => pad + homeTabBarSpace + 60, // above the search pill
          '/hadith' || '/profile' => pad + homeTabBarSpace - 4,
          _ => pad + 84, // above the reader's player
        };
        return Positioned(
          right: 16,
          bottom: bottom,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: easeOutStrong,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.6),
                  end: Offset.zero,
                ).animate(a),
                child: child,
              ),
            ),
            child: show ? _DonePill(goal: goal) : const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

class _DonePill extends ConsumerWidget {
  const _DonePill({required this.goal});
  final Goal? goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return PressScale(
      child: Material(
        color: c.accent,
        shape: const StadiumBorder(),
        elevation: 6,
        shadowColor: c.accent.withValues(alpha: 0.5),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () {
            final g = goal;
            if (g == null) return;
            HapticFeedback.mediumImpact();
            final today = dayOf(ref.read(clockProvider)());
            final done = ref.read(activityProvider)[dayKey(today)] ?? const {};
            if (!done.contains(g)) {
              ref.read(activityProvider.notifier).toggle(today, g);
            }
            final opened = ref.read(openedRoutineProvider.notifier);
            final from = opened.from;
            opened.clear();
            // Back to the Today list it was opened from.
            final router = ref.read(routerProvider);
            router.go('/home');
            if (from == '/today') router.push('/today');
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(Icons.check_rounded, color: c.onaccent),
                Text(
                  l.homeRoutineDone,
                  style: t.text.labelL.copyWith(color: c.onaccent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
