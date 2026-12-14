final _note = RegExp(r'^\(.*\)[.\s\d]*$');
final _ends = RegExp(r'(:|[.)]\s?\d)$');
final _tatweel = RegExp(
  'ـ+(?![ً-ٰٟ])'
  // Its mark moves to the letter before, when that has none.
  '|(?<![ً-ٰٟـ])ـ+(?=[ً-ٟ])',
);

/// A daily dua's text as running text. The source breaks it into short lines
/// that mean nothing; they are joined, and the words stay as received. A blank
/// line (a new paragraph), a line after a colon or a footnote number, and a
/// note in brackets ("(three times)") keep their own line.
String flowDua(String text) {
  final out = StringBuffer();
  var last = '';
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (last.isNotEmpty) {
      final own =
          line.isEmpty ||
          _note.hasMatch(line) ||
          _note.hasMatch(last) ||
          _ends.hasMatch(last);
      out.write(own ? '\n' : ' ');
    } else if (out.isNotEmpty) {
      out.write('\n');
    }
    out.write(line);
    last = line;
  }
  return out.toString().trim();
}

/// [flowDua] for the Arabic, without the strokes (tatweel) the source uses to
/// stretch words. They are decoration, not letters; one that must carry a mark
/// stays.
String flowDuaArabic(String text) => flowDua(text).replaceAll(_tatweel, '');
