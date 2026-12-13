import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens_ext.dart';
import 'platform/app_motion.dart';

/// The floating "cookie" button (Material 3 Expressive): its shape morphs and
/// turns a little while pressed. Memorise on Home, the note on Tafsir.
class CookieButton extends StatefulWidget {
  const CookieButton({
    super.key,
    required this.tooltip,
    required this.child,
    required this.onTap,
  });

  final String tooltip;

  /// The icon, about 30 px, in the button's icon colour.
  final Widget child;
  final VoidCallback onTap;

  @override
  State<CookieButton> createState() => _CookieButtonState();
}

class _CookieButtonState extends State<CookieButton>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController.unbounded(vsync: this);
  static final _rest = MaterialShapeBorder(shape: MaterialShapes.cookie9Sided);
  static final _down = MaterialShapeBorder(shape: MaterialShapes.cookie12Sided);

  void _to(double v) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = v;
      return;
    }
    _c.animateWith(SpringSimulation(AppMotion.press, _c.value, v, _c.velocity));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        excludeSemantics: true,
        child: Listener(
          onPointerDown: (_) => _to(1),
          onPointerUp: (_) => _to(0),
          onPointerCancel: (_) => _to(0),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final v = _c.value;
              return Transform.rotate(
                angle: 0.35 * v,
                child: Transform.scale(
                  scale: 1 - 0.06 * v,
                  child: Material(
                    color: c.accent,
                    shape: ShapeBorder.lerp(_rest, _down, v.clamp(0.0, 1.2)),
                    elevation: 6,
                    shadowColor: c.accent.withValues(alpha: 0.5),
                    child: child,
                  ),
                ),
              );
            },
            child: InkWell(
              customBorder: _rest,
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
              child: SizedBox.square(
                dimension: 64,
                child: Center(child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
