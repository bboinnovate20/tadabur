// Runs the native library built by hook/build.dart on the host (Linux).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DkShaper shaper;
  late String longLine;

  setUpAll(() {
    shaper = DkShaper.fromFile('assets/fonts/digitalkhatt.otf');
    final lines = (jsonDecode(
      File('assets/fixtures/page293.json').readAsStringSync(),
    ) as List).cast<String>();
    // Three page lines' worth of words, ending with an ayah-end sign.
    longLine = '${lines[2]} ${lines[3]} ${lines[4]}'.replaceAll(
      RegExp(r'\s+۝[٠-٩]+(?=\s)'),
      '',
    );
    longLine = '$longLine ۝١٢';
  });

  test('wraps to the width; only the last line is left at its own width', () {
    const width = 360.0;
    final p = DkParagraph.layout(shaper, longLine, width: width, fontSize: 28);
    expect(p.lines.length, greaterThan(2));
    final maxUnits = width / p.scale;
    for (final l in p.lines.take(p.lines.length - 1)) {
      expect(l.width, closeTo(maxUnits, maxUnits * 0.06));
    }
    expect(p.lines.last.width, lessThanOrEqualTo(maxUnits * 1.06));
    expect(p.height, greaterThanOrEqualTo(p.lines.length * p.lineHeight));
  });

  test('no word is lost or repeated when wrapping', () {
    final whole = shaper.shapeLine(longLine, tajweed: false).length;
    final p = DkParagraph.layout(
      shaper,
      longLine,
      width: 300,
      fontSize: 28,
      justify: false,
      tajweed: false,
    );
    final parts = p.lines.fold(0, (n, l) => n + l.glyphs.length);
    // Each line break drops one space glyph.
    expect(parts, whole - (p.lines.length - 1));
  });

  test('the ayah-end sign stays on the line of the last word', () {
    final words = longLine.split(' ');
    final p = DkParagraph.layout(
      shaper,
      longLine,
      width: 300,
      fontSize: 28,
      keepTogether: 2,
    );
    final lastLineGlyphs = shaper.shapeLine(
      '${words[words.length - 2]} ${words.last}',
      tajweed: true,
    );
    expect(
      p.lines.last.glyphs.length,
      greaterThanOrEqualTo(lastLineGlyphs.length),
    );
  });

  test('tajweed colours come back; off gives plain ink', () {
    DkParagraph at(bool tajweed) => DkParagraph.layout(
      shaper,
      longLine,
      width: 360,
      fontSize: 28,
      tajweed: tajweed,
    );
    bool coloured(DkParagraph p) =>
        p.lines.expand((l) => l.glyphs).any((g) => g.rgba != 0);
    expect(coloured(at(true)), isTrue);
    expect(coloured(at(false)), isFalse);
  });

  test('paints inside its box', () async {
    final p = DkParagraph.layout(shaper, longLine, width: 300, fontSize: 28);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    p.paint(canvas, ui.Offset.zero, shaper, ink: const ui.Color(0xFF000000));
    final image = await recorder.endRecording().toImage(300, p.height.ceil());
    final bytes = (await image.toByteData())!.buffer.asUint8List();
    expect(bytes.any((b) => b != 0), isTrue);
  });

  test('a tap on a coloured letter finds its colour', () {
    final p = DkParagraph.layout(shaper, longLine, width: 360, fontSize: 28);
    final colours = <int>{};
    for (var y = p.lineHeight / 2; y < p.height; y += p.lineHeight) {
      for (var x = 0.0; x < 360; x += 2) {
        final c = p.colourAt(ui.Offset(x, y));
        if (c != null) colours.add(c);
      }
    }
    final drawn = {
      for (final g in p.lines.expand((l) => l.glyphs))
        if (g.rgba >> 8 != 0) g.rgba >> 8,
    };
    expect(colours, isNotEmpty);
    expect(drawn.containsAll(colours), isTrue);
    expect(p.colourAt(const ui.Offset(10, -5)), isNull);
  });
}
