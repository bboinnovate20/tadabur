import 'hadith_pack_db.dart';

/// sunnah.com's English was typed at a fixed width: most lines end in the
/// middle of a sentence. This joins those lines, so the text wraps to the
/// screen, and keeps the real breaks: a new paragraph or speaker, and the
/// source in brackets ("[Muslim].").
String joinLines(String text) {
  final lines = [
    for (final line in text.trim().split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  if (lines.isEmpty) return '';
  final out = StringBuffer(lines.first);
  for (var i = 1; i < lines.length; i++) {
    final last = lines[i - 1], next = lines[i];
    // A line was cut by the width when the next word did not fit in it.
    final full =
        last.length + 1 + next.split(' ').first.length >= 62 &&
        last.length <= 130;
    final cut =
        !next.startsWith('[') && (full || _lowercase.hasMatch(next[0]));
    out
      ..write(cut ? ' ' : '\n')
      ..write(next);
  }
  return out.toString();
}

final _lowercase = RegExp('[a-z]');

extension HadithText on HadithData {
  /// The English to show, share and copy.
  String get english => joinLines(textEn);
}
