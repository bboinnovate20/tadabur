// Gate 2 of the mushaf page view (SPEC-catalog.md): for every line of the
// DigitalKhatt 1441 text, shaping with tajweed colours must give the same
// glyphs (count and ids) as shaping without, so colouring never drops a mark.
// Runs on the built pack in catalog/dist; skipped when it isn't there.
import 'dart:io';

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final pack = File('../catalog/dist/quran-v1.sqlite');
  test('every mark is drawn with tajweed colours on, on all 604 pages', () {
    final shaper = DkShaper.fromFile(
      'packages/dk_mushaf/assets/fonts/digitalkhatt.otf',
    );
    final db = sqlite3.open(pack.path, mode: OpenMode.readOnly);
    addTearDown(db.close);
    final rows = db.select(
      "SELECT page, line, text FROM mushaf_line WHERE mushaf_id = 'dk-1441' ORDER BY page, line",
    );
    expect(rows, hasLength(9046));
    final bad = <String>[];
    for (final r in rows) {
      final text = r['text'] as String;
      final plain = shaper
          .shapeLine(text, tajweed: false)
          .map((g) => g.gid)
          .toList();
      final coloured = shaper
          .shapeLine(text, tajweed: true)
          .map((g) => g.gid)
          .toList();
      if (!listEquals(plain, coloured)) bad.add('${r['page']}:${r['line']}');
    }
    expect(
      bad,
      isEmpty,
      reason: 'lines whose glyphs change with tajweed colours',
    );
  }, skip: pack.existsSync() ? false : 'build the catalog pack first');
}

bool listEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
