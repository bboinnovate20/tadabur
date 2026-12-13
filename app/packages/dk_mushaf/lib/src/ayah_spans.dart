// Which ayah each part of a mushaf page belongs to, read from the page text:
// every ayah ends with ۝ and its number in Arabic-Indic digits.
import 'dart:convert';

import 'mushaf_page_painter.dart';

/// Part of one line belonging to one ayah, as UTF-8 byte offsets into the
/// line (HarfBuzz glyph clusters are UTF-8 byte offsets).
typedef AyahSpan = ({int start, int end, int surah, int ayah});

/// The ayah spans of each line of a page. [lastSurah] is the surah of the
/// last ayah on the page; [topAyah] is the ayah at the top, used when the page
/// has no ayah end at all (an ayah longer than the page).
List<List<AyahSpan>> ayahSpansOfPage(
  List<String> lines, {
  required int lastSurah,
  required int topAyah,
}) {
  final titles = lines.where((l) => kindOf(l) == LineKind.surahTitle).length;
  // Pass 1: the ayah number of every ayah end, in page order.
  final ends = <int>[];
  for (final l in lines) {
    if (kindOf(l) != LineKind.text) continue;
    for (final m in _end.allMatches(l)) {
      ends.add(_number(m[1]!));
    }
  }
  var surah = lastSurah - titles;
  var next = 0; // index into ends
  final out = <List<AyahSpan>>[];
  for (final l in lines) {
    final kind = kindOf(l);
    if (kind == LineKind.surahTitle) surah++;
    if (kind != LineKind.text) {
      out.add(const []);
      continue;
    }
    final spans = <AyahSpan>[];
    var from = 0; // char index
    int ayahAt(int i) =>
        i < ends.length ? ends[i] : (ends.isEmpty ? topAyah : ends.last + 1);
    for (final m in _end.allMatches(l)) {
      spans.add((
        start: _bytes(l, from),
        end: _bytes(l, m.end),
        surah: surah,
        ayah: ayahAt(next),
      ));
      next++;
      from = m.end;
    }
    if (from < l.length) {
      spans.add((
        start: _bytes(l, from),
        end: _bytes(l, l.length),
        surah: surah,
        ayah: ayahAt(next),
      ));
    }
    out.add(spans);
  }
  return out;
}

final _end = RegExp('۝([٠-٩]+)');

int _number(String digits) => int.parse(
  String.fromCharCodes(digits.codeUnits.map((c) => c - 0x0660 + 0x30)),
);

int _bytes(String s, int chars) => utf8.encode(s.substring(0, chars)).length;
