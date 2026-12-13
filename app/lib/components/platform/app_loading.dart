import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens_ext.dart';
import 'app_motion.dart';

/// Material 3 Expressive loading indicator: a shape that morphs through the
/// Material shapes while it turns. Under reduced motion it holds still.
class AppLoading extends StatefulWidget {
  const AppLoading({super.key, this.size = 38, this.color});

  final double size;
  final Color? color;

  @override
  State<AppLoading> createState() => _AppLoadingState();
}

class _AppLoadingState extends State<AppLoading>
    with SingleTickerProviderStateMixin {
  static final _shapes = [
    MaterialShapes.softBurst,
    MaterialShapes.cookie9Sided,
    MaterialShapes.pentagon,
    MaterialShapes.pill,
    MaterialShapes.sunny,
    MaterialShapes.cookie4Sided,
    MaterialShapes.oval,
  ];

  /// One morph every 650 ms, as in the Material spec.
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 650 * _shapes.length),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.tokens.color.accent;
    final morph = AppMotion.curve(AppMotion.press);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final p = _c.value * _shapes.length;
            final i = p.floor() % _shapes.length;
            final t = morph.transform((p - p.floor()).clamp(0.0, 1.0));
            final shape = ShapeBorder.lerp(
              MaterialShapeBorder(shape: _shapes[i]),
              MaterialShapeBorder(shape: _shapes[(i + 1) % _shapes.length]),
              t,
            )!;
            return Transform.rotate(
              angle: _c.value * 2 * math.pi * 2,
              child: DecoratedBox(
                decoration: ShapeDecoration(shape: shape, color: color),
              ),
            );
          },
        ),
      ),
    );
  }
}
