import 'package:material_ui/material_ui.dart';

import '../design_system/tokens_ext.dart';

/// The app screens' background, cards and lines (Home, the Quran tab and the
/// tabs to come). One solid tint: soft lavender in light mode, a gentle night
/// indigo in dark mode. The Quran reader keeps its own reading background.
///
/// Fajr Clay (light only) takes its own warm tints from its Figma colours.
abstract final class ScreenTint {
  static bool _dark(BuildContext c) => c.tokens.brightness == Brightness.dark;
  static bool _clay(BuildContext c) => c.tokens.brand == TadabrBrand.fajrClay;

  static Color bg(BuildContext context) => _dark(context)
      ? const Color(0xFF2F2A64)
      : _clay(context)
      ? context.tokens.color.bg
      : const Color(0xFFECE8FA);

  /// Cards: white in light mode, a step lighter than the background in dark.
  static Color card(BuildContext context) =>
      _dark(context) ? const Color(0xFF3B3477) : context.tokens.color.surface;

  /// A light edge on every card so it never melts into the background.
  static Color edge(BuildContext context) => _dark(context)
      ? Colors.white.withValues(alpha: 0.14)
      : _clay(context)
      ? context.tokens.color.line
      : const Color(0xFFDCD6F2);

  /// Lines, rings and empty tracks on cards.
  static Color line(BuildContext context) =>
      _dark(context) ? const Color(0xFF6058AA) : context.tokens.color.line;

  /// The standard card look: [card] colour, light [edge], soft shadow.
  static BoxDecoration cardDecoration(BuildContext context, {double? radius}) =>
      BoxDecoration(
        color: card(context),
        borderRadius: BorderRadius.circular(
          radius ?? context.tokens.radius.card,
        ),
        border: Border.all(color: edge(context)),
        boxShadow: context.tokens.cardShadow,
      );
}
