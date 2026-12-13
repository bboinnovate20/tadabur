import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens.g.dart';
import '../../design_system/tokens_ext.dart';
import 'reading_settings.dart';

/// Every Quran sheet (go to, reciters, reading settings, colour key) opens
/// through here, so they all behave the same:
///  * on the root navigator, above the floating tab bar (never under it);
///  * with [reader], in the reader's colours (sepia by default, or the reader
///    theme picked), so the Quran's sheets match the page they belong to;
///    every other sheet takes the app's own colours in the theme picked;
///  * at least 40% of the screen high, unless [fit] (short sheets that
///    close on a pick);
///  * [title] and its [action] (Done, Cancel) stay pinned at the top while
///    the body scrolls under them. [builder] gives only the body; it should
///    scroll itself if it can be taller than the screen.
Future<T?> showQuranSheet<T>({
  required BuildContext context,
  required String title,
  String? action,
  bool reader = false,
  bool fit = false,
  double? heightFactor,
  required WidgetBuilder builder,
}) {
  final brightness = Theme.of(context).brightness;
  final p = reader
      ? ReaderPalette.of(
          ProviderScope.containerOf(context)
              .read(readingSettingsProvider)
              .themeFor(brightness),
        )
      : ReaderPalette.app(context);
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.bg,
    builder: (context) => ReaderColours(
      palette: p,
      child: _SheetFrame(
        title: title,
        action: action,
        palette: p,
        fit: fit,
        heightFactor: heightFactor,
        body: Builder(builder: builder),
      ),
    ),
  );
}

/// Handle, pinned header, then the body. A hairline appears under the
/// header once the body has scrolled under it.
class _SheetFrame extends StatefulWidget {
  const _SheetFrame({
    required this.title,
    required this.action,
    required this.palette,
    required this.fit,
    required this.heightFactor,
    required this.body,
  });
  final String title;
  final String? action;
  final bool fit;

  /// A fixed height, as a share of the screen (0.5 = half).
  final double? heightFactor;
  final ReaderPalette palette;
  final Widget body;

  @override
  State<_SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<_SheetFrame> {
  var _scrolled = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = widget.palette;
    final screen = MediaQuery.sizeOf(context).height;
    return ConstrainedBox(
      constraints: switch (widget.heightFactor) {
        final f? => BoxConstraints.tightFor(height: screen * f),
        null => BoxConstraints(minHeight: widget.fit ? 0 : screen * 0.4),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.muted.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: _scrolled ? p.line : p.line.withValues(alpha: 0),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.displayM.copyWith(color: p.ink),
                  ),
                ),
                if (widget.action case final a?)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(a),
                  ),
              ],
            ),
          ),
          Flexible(
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (n) {
                if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
                  final s = n.metrics.pixels > 0;
                  if (s != _scrolled) setState(() => _scrolled = s);
                }
                return false;
              },
              child: widget.body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gives [child] the reader's palette as the app's colour tokens and Material
/// colour scheme, so widgets written against `context.tokens` take the
/// reader's colours without knowing about them.
class ReaderColours extends StatelessWidget {
  const ReaderColours({super.key, required this.palette, required this.child});
  final ReaderPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final base = context.tokens;
    final tokens = TadabrTokens(
      brightness: p.brightness,
      brand: base.brand,
      color: TadabrColorTokens(
        bg: p.bg,
        surface: p.surface,
        ink: p.ink,
        muted: p.muted,
        line: p.line,
        accent: p.accent,
        onaccent: p.onaccent,
        accentsoft: p.accentsoft,
        gold: p.gold,
        goldhi: base.color.goldhi,
        goldsoft: p.goldsoft,
        goldink: p.goldink,
        hero1: base.color.hero1,
        hero2: base.color.hero2,
        onhero: base.color.onhero,
      ),
      space: base.space,
      radius: base.radius,
      text: base.text,
      cardShadow: base.cardShadow,
    );
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          brightness: p.brightness,
          primary: p.accent,
          onPrimary: p.onaccent,
          surface: p.bg,
          onSurface: p.ink,
          onSurfaceVariant: p.muted,
          outline: p.line,
          outlineVariant: p.line,
        ),
        extensions: [tokens],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: p.ink),
        child: child,
      ),
    );
  }
}
