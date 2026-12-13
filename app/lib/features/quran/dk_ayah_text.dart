import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:flutter/widgets.dart';

import 'reading_settings.dart';
import 'tajweed.dart';

/// One ayah in DigitalKhatt with its tajweed colours, wrapped to the width:
/// every line but the last justified as on the mushaf page, the ayah-end
/// sign kept on the last word's line. Screen readers get [label].
class DkAyahText extends StatelessWidget {
  const DkAyahText({
    super.key,
    required this.shaper,
    required this.ayahId,
    required this.text,
    required this.ayah,
    required this.fontSize,
    required this.ink,
    required this.label,
    this.maxLines,
    this.tajweed = true,
    this.onTapColour,
    this.withEnd = true,
    this.theme,
    this.centre = false,
    this.justify = true,
  });

  /// Each line centred (the player, share cards) instead of right-aligned.
  final bool centre;

  /// Lines but the last stretched to the width, as on the page.
  final bool justify;

  final DkShaper shaper;
  final int ayahId;

  /// The ayah's DigitalKhatt 1441 text, without its end sign.
  final String text;
  final int ayah;
  final double fontSize;
  final Color ink;
  final String label;
  final int? maxLines;

  /// Draws DigitalKhatt's tajweed colours (otherwise all [ink]).
  final bool tajweed;

  /// Paints each rule in its key colour for this theme (otherwise the
  /// engine's own colours).
  final ReaderTheme? theme;

  /// Ends with the ayah-end sign and [ayah]'s number.
  final bool withEnd;

  /// A tap on a coloured letter: its colour (0xRRGGBB).
  final ValueChanged<int>? onTapColour;

  /// Shaping is the costly part: layouts are kept while the reader scrolls.
  static final _cache =
      <(int, double, double, bool, bool, bool), DkParagraph>{};
  static const _cacheSize = 120;

  DkParagraph _layout(double width) {
    final key = (ayahId, width, fontSize, tajweed, withEnd, justify);
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit; // most recent last
    final p = DkParagraph.layout(
      shaper,
      // DigitalKhatt draws its own ornament around ۝ and the digits.
      withEnd ? '$text ۝${arabicDigits(ayah)}' : text,
      width: width,
      fontSize: fontSize,
      keepTogether: withEnd ? 2 : 1,
      tajweed: tajweed,
      justify: justify,
    );
    if (_cache.length >= _cacheSize) _cache.remove(_cache.keys.first);
    return _cache[key] = p;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final p = _layout(box.maxWidth);
      final lines = maxLines == null
          ? p.lines.length
          : p.lines.length.clamp(0, maxLines!);
      final painted = CustomPaint(
        size: Size(box.maxWidth, p.heightOf(lines)),
        painter: _DkAyahPainter(p, shaper, ink, theme, centre: centre),
      );
      // Clipped only when lines are cut off (previews); otherwise every
      // mark is inside the box measured for it.
      final paint = lines < p.lines.length ? ClipRect(child: painted) : painted;
      return Semantics(
        label: label,
        textDirection: TextDirection.rtl,
        excludeSemantics: true,
        child: onTapColour == null || !tajweed
            ? paint
            : GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapUp: (d) {
                  final rgb = p.colourAt(d.localPosition);
                  if (rgb != null) onTapColour!(rgb);
                },
                child: paint,
              ),
      );
    },
  );
}

class _DkAyahPainter extends CustomPainter {
  _DkAyahPainter(
    this.paragraph,
    this.shaper,
    this.ink,
    this.theme, {
    this.centre = false,
  });
  final bool centre;
  final DkParagraph paragraph;
  final DkShaper shaper;
  final Color ink;
  final ReaderTheme? theme;

  @override
  void paint(Canvas canvas, Size size) => paragraph.paint(
    canvas,
    Offset.zero,
    shaper,
    ink: ink,
    centre: centre,
    colourOf: theme == null
        ? null
        : (rgb) => TajweedRule.ofDigitalKhatt(rgb)?.colour(theme!),
  );

  @override
  bool shouldRepaint(_DkAyahPainter old) =>
      !identical(old.paragraph, paragraph) ||
      old.ink != ink ||
      old.centre != centre ||
      old.theme != theme;
}
