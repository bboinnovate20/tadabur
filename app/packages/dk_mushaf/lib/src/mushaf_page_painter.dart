// Draws one 15-line mushaf page, following DigitalKhatt/mushaf-android's
// drawPage/drawLine (MIT): fixed page geometry, lines justified to the page
// width by the HarfBuzz fork (letters stretched via variable-font tatweel
// axes), surah titles and the basmala centred, and each glyph painted in its
// tajweed colour after shaping.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'dk_shaper.dart';

enum LineKind { text, surahTitle, basmala }

LineKind kindOf(String line) {
  if (line.startsWith('سُورَةُ')) return LineKind.surahTitle;
  if (line.startsWith('بِسْمِ ') && line.split(' ').length == 4) {
    return LineKind.basmala;
  }
  return LineKind.text;
}

/// Width of a page's text block in font units, for a canvas [width] wide.
/// Lines are justified to this width, so it is the same at every screen size.
double pageWidthInFontUnits(double width, int upem) {
  final scale = (width / 17) * 0.9 / upem;
  return (width - 2 * width / 42.5) / scale;
}

void paintMushafPage(
  ui.Canvas canvas,
  ui.Size size,
  DkShaper shaper,
  List<String> lines, {
  bool justify = true,
  bool tajweed = true,
  ui.Color ink = const ui.Color(0xFF1C1A33),
  bool centreAll = false,
  bool Function(int line, int cluster)? highlighted,
  ui.Color highlight = const ui.Color(0x332E7D5B),
  ui.Color? Function(int rgb)? colourOf,
}) {
  final w = size.width, h = size.height;
  final charHeight = (w / 17) * 0.9;
  final interLine = h / 15;
  final yStart = interLine * 0.72;
  final xPadding = w / 42.5;
  final scale = charHeight / shaper.upem;
  final xStart = w - xPadding;
  final pageWidth = pageWidthInFontUnits(w, shaper.upem);
  final paint = ui.Paint()..isAntiAlias = true;

  for (var li = 0; li < lines.length; li++) {
    // Titles and the basmala are centred; on pages 1 and 2 every line is.
    final centred = centreAll || kindOf(lines[li]) != LineKind.text;
    final glyphs = shaper.shapeLine(
      lines[li],
      lineWidth: (justify && !centred) ? pageWidth.round() : 0,
      tajweed: tajweed,
    );
    var lineWidth = 0;
    for (final g in glyphs) {
      lineWidth += g.xAdvance;
    }

    canvas.save();
    canvas.translate(xStart, yStart + li * interLine);
    var s = scale;
    if (lineWidth > pageWidth) {
      s = scale * pageWidth / lineWidth; // too long: shrink to fit
    }
    canvas.scale(s, -s);
    if (centred) canvas.translate(-(pageWidth * scale / s - lineWidth) / 2, 0);

    // The highlighted ayah: one soft band behind each run of its glyphs.
    if (highlighted != null) {
      final band = ui.Paint()..color = highlight;
      final lineUnits = interLine / s;
      var x = 0.0;
      double? runEnd;
      void flush(double runStart) {
        if (runEnd == null) return;
        canvas.drawRRect(
          ui.RRect.fromLTRBR(
            runStart,
            -lineUnits * 0.36,
            runEnd!,
            lineUnits * 0.64,
            ui.Radius.circular(lineUnits * 0.12),
          ),
          band,
        );
        runEnd = null;
      }

      var runStart = 0.0;
      for (var i = glyphs.length - 1; i >= 0; i--) {
        final g = glyphs[i];
        final right = x;
        x -= g.xAdvance;
        if (highlighted(li, g.cluster)) {
          runEnd ??= right;
          runStart = x;
        } else {
          flush(runStart);
        }
      }
      flush(runStart);
    }

    // Walk right to left from the right margin (glyphs are in visual left-to-right order).
    for (var i = glyphs.length - 1; i >= 0; i--) {
      final g = glyphs[i];
      canvas.translate(-g.xAdvance.toDouble(), 0);
      final rgb = g.rgba >> 8;
      paint.color = (tajweed && rgb != 0)
          ? colourOf?.call(rgb) ?? ui.Color(0xFF000000 | rgb)
          : ink;
      canvas.save();
      canvas.translate(g.xOffset.toDouble(), g.yOffset.toDouble());
      canvas.drawPath(shaper.glyphPath(g), paint);
      canvas.restore();
    }
    canvas.restore();
  }
}

/// The tajweed colour (0xRRGGBB) of the letter at [point] on a page painted
/// by [paintMushafPage] with the same arguments, or null for plain ink or
/// empty space. Marks have no width: the letter counts with its marks.
int? mushafColourAt(
  ui.Size size,
  DkShaper shaper,
  List<String> lines,
  ui.Offset point, {
  bool justify = true,
  bool centreAll = false,
}) {
  final w = size.width, h = size.height;
  final charHeight = (w / 17) * 0.9;
  final interLine = h / 15;
  final yStart = interLine * 0.72;
  final xStart = w - w / 42.5;
  final scale = charHeight / shaper.upem;
  final pageWidth = pageWidthInFontUnits(w, shaper.upem);
  // The line whose band (as the highlight draws it) holds the point.
  final li = ((point.dy - yStart + interLine * 0.64) / interLine).floor();
  if (li < 0 || li >= lines.length) return null;
  final centred = centreAll || kindOf(lines[li]) != LineKind.text;
  final glyphs = shaper.shapeLine(
    lines[li],
    lineWidth: (justify && !centred) ? pageWidth.round() : 0,
  );
  var lineWidth = 0;
  for (final g in glyphs) {
    lineWidth += g.xAdvance;
  }
  final s = lineWidth > pageWidth ? scale * pageWidth / lineWidth : scale;
  final shift = centred ? -(pageWidth * scale / s - lineWidth) / 2 : 0.0;
  final u = (point.dx - xStart) / s - shift; // font units, ≤ 0 inside the line
  var right = 0.0;
  for (var i = glyphs.length - 1; i >= 0; i--) {
    final g = glyphs[i];
    final left = right - g.xAdvance;
    if (g.xAdvance > 0 && u >= left && u < right) {
      for (final o in glyphs) {
        if (o.cluster == g.cluster && (o.rgba >> 8) != 0) return o.rgba >> 8;
      }
      return null;
    }
    right = left;
  }
  return null;
}

/// [CustomPainter] for one mushaf page. Give it a size with the page's aspect
/// ratio (the spike used 1080 × 1700).
class MushafPagePainter extends CustomPainter {
  MushafPagePainter({
    required this.shaper,
    required this.lines,
    this.justify = true,
    this.tajweed = true,
    this.ink = const ui.Color(0xFF1C1A33),
  });

  final DkShaper shaper;
  final List<String> lines;
  final bool justify, tajweed;
  final ui.Color ink;

  @override
  void paint(ui.Canvas canvas, ui.Size size) => paintMushafPage(
    canvas,
    size,
    shaper,
    lines,
    justify: justify,
    tajweed: tajweed,
    ink: ink,
  );

  @override
  bool shouldRepaint(MushafPagePainter old) =>
      !identical(old.shaper, shaper) ||
      !identical(old.lines, lines) ||
      old.justify != justify ||
      old.tajweed != tajweed ||
      old.ink != ink;
}
