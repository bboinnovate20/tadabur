import 'package:flutter/physics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import 'platform/app_motion.dart';

/// Strong ease-out (Emil Kowalski's `--ease-out`): fast start, soft landing.
const easeOutStrong = Cubic(0.23, 1, 0.32, 1);

/// Shared motion. Everything here is
/// decorative and never blocks taps. With reduced motion on, elements only
/// fade in quickly (gentler, not zero).
extension OnboardingMotion on Widget {
  /// Fades the widget in, rising [dy] px, optionally scaling from [scaleFrom]
  /// around [alignment]. [curve] defaults to [easeOutStrong].
  Widget enter(
    BuildContext context, {
    Duration delay = Duration.zero,
    Duration duration = const Duration(milliseconds: 260),
    double dy = 10,
    double? scaleFrom,
    double blur = 0,
    Alignment alignment = Alignment.center,
    Curve curve = easeOutStrong,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return animate().fadeIn(duration: const Duration(milliseconds: 150));
    }
    var a = animate(delay: delay)
        .fadeIn(duration: duration, curve: easeOutStrong);
    if (dy != 0) {
      a = a.moveY(begin: dy, end: 0, duration: duration, curve: curve);
    }
    if (blur > 0) {
      a = a.blur(
        begin: Offset(blur, blur),
        end: Offset.zero,
        duration: duration,
        curve: curve,
      );
    }
    if (scaleFrom != null) {
      a = a.scale(
        begin: Offset(scaleFrom, scaleFrom),
        end: const Offset(1, 1),
        alignment: alignment,
        duration: duration,
        curve: curve,
      );
    }
    return a;
  }
}

/// Press feedback (Material 3 Expressive): the child shrinks a little while a
/// finger is down and springs back with a small overshoot on release. The
/// spring keeps its velocity if the press changes mid-way. Off under reduced
/// motion.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.pressed = 0.96});
  final Widget child;

  /// Scale while pressed.
  final double pressed;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController.unbounded(vsync: this, value: 1);

  void _to(double target) => _c.animateWith(
    SpringSimulation(AppMotion.press, _c.value, target, _c.velocity),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _to(widget.pressed),
      onPointerUp: (_) => _to(1),
      onPointerCancel: (_) => _to(1),
      child: ScaleTransition(scale: _c, child: widget.child),
    );
  }
}
