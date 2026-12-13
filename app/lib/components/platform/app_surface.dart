import 'package:flutter/foundation.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens_ext.dart';

/// Glass for a few floating surfaces (tab bar, search pill, Done pill).
///
/// Release builds: glass on iOS only; Android keeps the Material 3 Expressive
/// surface ([fallback]). Debug and profile builds can preview the glass on
/// Android with `--dart-define=PREVIEW_GLASS=true`. With reduced motion or
/// high contrast on, the solid fallback is used everywhere.
bool glassEnabled(BuildContext context) {
  final m = MediaQuery.of(context);
  if (m.highContrast || m.disableAnimations) return false;
  if (defaultTargetPlatform == TargetPlatform.iOS) return true;
  return !kReleaseMode && const bool.fromEnvironment('PREVIEW_GLASS');
}

/// A floating surface: Liquid Glass where [glassEnabled], otherwise
/// [fallback] (the Material surface it had before).
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.radius,
    required this.fallback,
    required this.child,
  });

  /// Corner radius; use half the height for a pill.
  final double radius;

  /// The non-glass look: wraps [child] as the surface did before.
  final Widget Function(Widget child) fallback;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!glassEnabled(context)) return fallback(child);
    final dark = context.tokens.brightness == Brightness.dark;
    return LiquidGlassLayer(
      settings: dark
          ? LiquidGlassSettings.ios27RegularDark()
          : LiquidGlassSettings.ios27RegularLight(),
      defaultAppearance: LiquidGlassAppearance.ios27Regular(
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: LiquidGlass(
        shape: LiquidRoundedSuperellipse(borderRadius: radius),
        child: child,
      ),
    );
  }
}
