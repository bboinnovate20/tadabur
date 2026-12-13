import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A notable person who carried a name, with a checked Shamela page link.
typedef Bearer = ({String name, String note, String? source});

/// One reviewed entry from `assets/fixtures/names.json`.
///
/// Researched through Shamela's MCP ahead of time; meanings and notes are in
/// our own words and every entry is checked by a reviewer (`checked_by`)
/// before it is used. Name meanings are a complement to the app, not core.
class ReviewedName {
  const ReviewedName({
    required this.spellings,
    required this.arabic,
    required this.meaning,
    required this.bearers,
    required this.sources,
  });

  /// Latin spellings that match this name. Common variants (a feminine -t or
  /// -tu ending, doubled vowels) match automatically; list the rest here
  /// (e.g. Ibrohim for Ibrahim).
  final List<String> spellings;
  final String arabic, meaning;
  final List<Bearer> bearers;

  /// Checked references for the meaning (Shamela page links).
  final List<String> sources;

  /// Only checked entries are used; unchecked drafts are ignored.
  static List<ReviewedName> parse(Map<String, dynamic> json) => [
    for (final n in (json['names'] as List).cast<Map<String, dynamic>>())
      if ((n['checked_by'] as String?)?.isNotEmpty ?? false)
        ReviewedName(
          spellings: (n['spellings'] as List).cast<String>(),
          arabic: n['arabic'] as String,
          meaning: n['meaning'] as String,
          bearers: [
            for (final b
                in (n['bearers'] as List? ?? const [])
                    .cast<Map<String, dynamic>>())
              (
                name: b['name'] as String,
                note: b['note'] as String,
                source: b['source'] as String?,
              ),
          ],
          sources: (n['sources'] as List? ?? const []).cast<String>(),
        ),
  ];
}

/// A matching key for a Latin spelling, so common variants meet:
/// - case, spaces, apostrophes, hyphens and Latin accents are ignored
///   (A'isha, Aïsha, aisha);
/// - doubled vowels shrink: ee/ii → i, oo/uu/ou → u, aa → a
///   (Ibraheem → ibrahim, Yousuf → yusuf);
/// - a feminine ending -atu / -at / -ah becomes -a
///   (Aishatu, Aishat, Aishah → aisha).
String normaliseName(String name) {
  const accents = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'ā': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'ī': 'i',
    'í': 'i',
    'ï': 'i',
    'î': 'i',
    'ō': 'o',
    'ó': 'o',
    'ö': 'o',
    'ū': 'u',
    'ú': 'u',
    'ü': 'u',
    'ş': 's',
    'ç': 'c',
    'ḥ': 'h',
    'ṣ': 's',
    'ḍ': 'd',
    'ṭ': 't',
    'ẓ': 'z',
  };
  final b = StringBuffer();
  for (final ch in name.trim().toLowerCase().split('')) {
    final c = accents[ch] ?? ch;
    if (RegExp('[a-z]').hasMatch(c)) b.write(c);
  }
  var s = b.toString();
  String before;
  do {
    before = s;
    s = s
        .replaceAll('ee', 'i')
        .replaceAll('ii', 'i')
        .replaceAll('oo', 'u')
        .replaceAll('ou', 'u')
        .replaceAll('uu', 'u')
        .replaceAll('aa', 'a');
  } while (s != before);
  for (final (ending, keep) in [('atu', 'a'), ('at', 'a'), ('ah', 'a')]) {
    if (s.length > ending.length + 2 && s.endsWith(ending)) {
      s = s.substring(0, s.length - ending.length) + keep;
      break;
    }
  }
  return s;
}

/// The reviewed names, looked up by any matching spelling. Loaded at start-up.
class NameDirectory {
  NameDirectory(List<ReviewedName> names)
    : _byKey = {
        for (final n in names)
          for (final s in n.spellings) normaliseName(s): n,
      };

  static final empty = NameDirectory(const []);

  final Map<String, ReviewedName> _byKey;

  /// The entry for [name], or null if it isn't on the reviewed list.
  ReviewedName? lookUp(String name) {
    final key = normaliseName(name);
    return key.isEmpty ? null : _byKey[key];
  }
}

/// Overridden in `main` with the list from `assets/fixtures/names.json`.
final nameDirectoryProvider = Provider<NameDirectory>(
  (ref) => NameDirectory.empty,
);
