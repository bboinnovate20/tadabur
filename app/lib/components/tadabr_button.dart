import 'package:material_ui/material_ui.dart';

import '../design_system/tokens_ext.dart';

enum TadabrButtonKind { primary, secondary, onHero, text, gold, danger }

/// The Figma "Button" component: 54 high, full width, Label/L. Fully rounded
/// in the app (decided 19 Nov 2026; Figma still uses radius/button).
/// Primary (accent), Secondary (surface + line), On hero (light on the purple
/// gradient), Text (no fill; [textColor] defaults to accent) and Gold (the
/// secondary brand colour, for a screen's main action in its bottom bar).
class TadabrButton extends StatelessWidget {
  const TadabrButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = TadabrButtonKind.primary,
    this.textColor,
    this.icon,
  });

  /// An icon before the label.
  final Widget? icon;

  final String label;
  final VoidCallback? onPressed;
  final TadabrButtonKind kind;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final (Color? bg, Color fg, BorderSide side) = switch (kind) {
      TadabrButtonKind.primary => (c.accent, c.onaccent, BorderSide.none),
      TadabrButtonKind.secondary => (
        c.surface,
        c.ink,
        BorderSide(color: c.line),
      ),
      TadabrButtonKind.onHero => (c.onhero, c.hero1, BorderSide.none),
      TadabrButtonKind.text => (null, textColor ?? c.accent, BorderSide.none),
      // Dark ink on gold in both modes (7:1 and more).
      TadabrButtonKind.gold => (c.gold, _onGold, BorderSide.none),
      // Deleting for good: white on red (5.4:1).
      TadabrButtonKind.danger => (
        const Color(0xFFC0392B),
        Colors.white,
        BorderSide.none,
      ),
    };
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: Material(
          color: bg ?? Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: side,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    if (icon case final i?)
                      IconTheme.merge(
                        data: IconThemeData(color: fg, size: 20),
                        child: i,
                      ),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.text.labelL.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _onGold = Color(0xFF1C1A33);

/// A screen's actions pinned to the bottom, above the system bar, on the
/// screen's own background. Buttons share the width ([flex] each).
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // No fill of its own: the screen's background shows through.
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: Row(
          spacing: 12,
          children: [for (final w in children) Expanded(child: w)],
        ),
      ),
    );
  }
}
