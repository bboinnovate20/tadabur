// Runs the native library built by hook/build.dart on the host (Linux).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DkShaper shaper;
  late List<String> lines;

  setUpAll(() {
    shaper = DkShaper.fromFile('assets/fonts/digitalkhatt.otf');
    lines = (jsonDecode(
      File('assets/fixtures/page293.json').readAsStringSync(),
    ) as List).cast<String>();
  });

  int widthOf(List<ShapedGlyph> glyphs) =>
      glyphs.fold(0, (sum, g) => sum + g.xAdvance);

  test('loads the font', () {
    expect(shaper.upem, greaterThan(0));
    expect(lines, hasLength(15));
  });

  test('shapes a line', () {
    final glyphs = shaper.shapeLine(lines[1], tajweed: false);
    expect(glyphs, isNotEmpty);
    expect(glyphs.every((g) => g.rgba == 0), isTrue);
  });

  test('justifies a line to the target width ± 10 units', () {
    final target = pageWidthInFontUnits(1080, shaper.upem).round();
    expect(
      widthOf(shaper.shapeLine(lines[1], lineWidth: target)),
      closeTo(target, 10),
    );
  });

  // The fork's justifier is approximate: on page 293 most lines land within
  // ±45 units, but line 5 overshoots by 234 (the painter shrinks it) and
  // line 13 is 931 short. The spike shows the same widths.
  test('every text line justifies to within 6% of the target', () {
    final target = pageWidthInFontUnits(1080, shaper.upem).round();
    for (final line in lines.where((l) => kindOf(l) == LineKind.text)) {
      expect(
        widthOf(shaper.shapeLine(line, lineWidth: target)),
        closeTo(target, target * 0.06),
        reason: line,
      );
    }
  });

  test('tajweed colours come back per glyph', () {
    final coloured = lines
        .expand((l) => shaper.shapeLine(l))
        .where((g) => g.rgba != 0);
    expect(coloured, isNotEmpty);
  });

  test('page 293 matches the spike render', () async {
    const size = ui.Size(1080, 1700);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      ui.Offset.zero & size,
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    paintMushafPage(canvas, size, shaper, lines);
    final image = await recorder.endRecording().toImage(1080, 1700);
    final actual = (await image.toByteData())!.buffer.asUint8List();

    final codec = await ui.instantiateImageCodec(
      File('test/reference/page293_justified_tajweed.png').readAsBytesSync(),
    );
    final ref = (await (await codec.getNextFrame()).image.toByteData())!.buffer
        .asUint8List();

    expect(actual.length, ref.length);
    var differing = 0;
    for (var i = 0; i < actual.length; i += 4) {
      if ((actual[i] - ref[i]).abs() > 8 ||
          (actual[i + 1] - ref[i + 1]).abs() > 8 ||
          (actual[i + 2] - ref[i + 2]).abs() > 8) {
        differing++;
      }
    }
    expect(differing / (actual.length / 4), lessThan(0.001));
  });

  test('a tap finds the tajweed colour the page painted there', () {
    const size = ui.Size(1080, 1700);
    final found = <int>{};
    for (var y = 0.0; y < size.height; y += 8) {
      for (var x = 0.0; x < size.width; x += 6) {
        final c = mushafColourAt(size, shaper, lines, ui.Offset(x, y));
        if (c != null) found.add(c);
      }
    }
    final drawn = {
      for (final l in lines)
        for (final g in shaper.shapeLine(l))
          if (g.rgba >> 8 != 0) g.rgba >> 8,
    };
    expect(found, isNotEmpty);
    expect(drawn.containsAll(found), isTrue);
    expect(mushafColourAt(size, shaper, lines, const ui.Offset(5, 5)), isNull);
  });
}
