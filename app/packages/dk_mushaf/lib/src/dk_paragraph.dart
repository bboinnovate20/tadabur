// Free-flowing DigitalKhatt text (an ayah in a list, not a mushaf page): words
// wrapped to a width, every line but the last justified the way the page view
// justifies its lines, each glyph painted in its tajweed colour.
import 'dart:ui' as ui;

import 'dk_shaper.dart';

/// [text] laid out in lines no wider than [width] logical pixels, the font's
/// em [fontSize] pixels tall.
class DkParagraph {
  DkParagraph._(
    this.lines,
    this.scale,
    this.width,
    this.lineHeight,
    this.topInset,
    this.bottomInset,
  );

  /// Wraps [text] at spaces. [keepTogether] is how many final words stay on
  /// one line (e.g. 2 for the last word and the ayah-end sign after it).
  factory DkParagraph.layout(
    DkShaper shaper,
    String text, {
    required double width,
    required double fontSize,
    double lineSpacing = 1.9,
    bool tajweed = true,
    bool justify = true,
    int keepTogether = 1,
  }) {
    final scale = fontSize / shaper.upem;
    final maxUnits = width / scale;
    final words = text.split(' ').where((w) => w.isNotEmpty).toList();
    // Units that must not be split: the last [keepTogether] words are one.
    final tail = keepTogether.clamp(1, words.length).toInt();
    final units = [
      ...words.sublist(0, words.length - tail),
      words.sublist(words.length - tail).join(' '),
    ];

    int natural(String line) => _width(shaper.shapeLine(line, tajweed: false));

    final texts = <String>[];
    var current = '';
    for (final u in units) {
      final candidate = current.isEmpty ? u : '$current $u';
      if (current.isNotEmpty && natural(candidate) > maxUnits) {
        texts.add(current);
        current = u;
      } else {
        current = candidate;
      }
    }
    if (current.isNotEmpty) texts.add(current);

    final lines = <DkLine>[
      for (var i = 0; i < texts.length; i++)
        DkLine(
          shaper.shapeLine(
            texts[i],
            // One word alone is never stretched across the line.
            lineWidth: justify && i < texts.length - 1 && texts[i].contains(' ')
                ? maxUnits.round()
                : 0,
            tajweed: tajweed,
          ),
        ),
    ];
    // Stacked marks (ḍamma over hamza over alif) can rise above a line's
    // box, and some letters reach below it: measure the ink of the first and
    // last lines so nothing is cut.
    final lineHeight = fontSize * lineSpacing;
    double ink(DkLine line, {required bool above}) {
      var extent = 0.0;
      for (final g in line.glyphs) {
        final b = shaper.glyphPath(g).getBounds(); // font units, y up
        final y = above ? b.bottom + g.yOffset : -(b.top + g.yOffset);
        if (y > extent) extent = y;
      }
      return extent * scale;
    }

    final topInset = lines.isEmpty
        ? 0.0
        : (ink(lines.first, above: true) - lineHeight * _baseline).clamp(
            0.0,
            double.infinity,
          );
    final bottomInset = lines.isEmpty
        ? 0.0
        : (ink(lines.last, above: false) - lineHeight * (1 - _baseline)).clamp(
            0.0,
            double.infinity,
          );
    return DkParagraph._(
      lines,
      scale,
      width,
      lineHeight,
      topInset + 2,
      bottomInset + 2,
    );
  }

  final List<DkLine> lines;

  /// Pixels per font unit.
  final double scale;
  final double width, lineHeight;

  /// Extra room above the first line and below the last for their ink.
  final double topInset, bottomInset;

  /// Where the baseline sits in a line box, from its top.
  static const _baseline = 0.62;

  double get height => topInset + lines.length * lineHeight + bottomInset;

  /// Height when only the first [count] lines are shown.
  double heightOf(int count) =>
      topInset + count * lineHeight + (count >= lines.length ? bottomInset : 0);

  /// The tajweed colour (0xRRGGBB) at [p] (relative to the paragraph's top
  /// left), or null for plain ink or empty space. Marks have no width, so the
  /// letter under [p] counts with all the marks in its cluster.
  int? colourAt(ui.Offset p) {
    final li = ((p.dy - topInset) / lineHeight).floor();
    if (li < 0 || li >= lines.length) return null;
    final glyphs = lines[li].glyphs;
    final maxUnits = width / scale;
    final lineWidth = lines[li].width;
    final s = lineWidth > maxUnits ? scale * maxUnits / lineWidth : scale;
    final x = (width - p.dx) / s; // font units from the right edge
    var right = 0.0;
    for (var i = glyphs.length - 1; i >= 0; i--) {
      final g = glyphs[i];
      final left = right + g.xAdvance;
      if (g.xAdvance > 0 && x >= right && x < left) {
        for (final o in glyphs) {
          if (o.cluster == g.cluster && (o.rgba >> 8) != 0) return o.rgba >> 8;
        }
        return null;
      }
      right = left;
    }
    return null;
  }

  /// Paints right-aligned (right to left) at [offset], or each line centred
  /// with [centre]. Tajweed-coloured glyphs keep their colour, or take
  /// [colourOf]'s for it; the rest are [ink].
  void paint(
    ui.Canvas canvas,
    ui.Offset offset,
    DkShaper shaper, {
    required ui.Color ink,
    ui.Color? Function(int rgb)? colourOf,
    bool centre = false,
  }) {
    final paint = ui.Paint()..isAntiAlias = true;
    final maxUnits = width / scale;
    for (var li = 0; li < lines.length; li++) {
      final glyphs = lines[li].glyphs;
      final lineWidth = lines[li].width;
      // The justifier is approximate: a line that overshoots is shrunk to fit.
      final s = lineWidth > maxUnits ? scale * maxUnits / lineWidth : scale;
      canvas.save();
      // Baseline a little below the middle of the line box, as on the page.
      final slack = centre && lineWidth < maxUnits
          ? (maxUnits - lineWidth) * s / 2
          : 0.0;
      canvas.translate(
        offset.dx + width - slack,
        offset.dy + topInset + li * lineHeight + lineHeight * _baseline,
      );
      canvas.scale(s, -s);
      for (var i = glyphs.length - 1; i >= 0; i--) {
        final g = glyphs[i];
        canvas.translate(-g.xAdvance.toDouble(), 0);
        final rgb = g.rgba >> 8;
        paint.color = rgb == 0
            ? ink
            : colourOf?.call(rgb) ?? ui.Color(0xFF000000 | rgb);
        canvas.save();
        canvas.translate(g.xOffset.toDouble(), g.yOffset.toDouble());
        canvas.drawPath(shaper.glyphPath(g), paint);
        canvas.restore();
      }
      canvas.restore();
    }
  }
}

/// One shaped line, glyphs in visual left-to-right order.
class DkLine {
  DkLine(this.glyphs) : width = _width(glyphs);
  final List<ShapedGlyph> glyphs;

  /// Width in font units.
  final int width;
}

int _width(List<ShapedGlyph> glyphs) =>
    glyphs.fold(0, (sum, g) => sum + g.xAdvance);
