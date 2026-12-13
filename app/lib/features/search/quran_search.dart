import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/quran/quran_providers.dart';
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;

/// Quran search, as decided in SPEC-search.md (12 Nov 2026): references are
/// resolved by code; everything else is keyword search, over the Arabic
/// (diacritics ignored) and over Saheeh International (simple English word
/// forms). Offline, on the pack. Meaning search and the on-device model come
/// later, with their own spec.

/// A reference typed by the person: a surah, or a surah and ayah.
typedef QuranRef = ({int surah, int? ayah});

/// One keyword match, with where the words matched in the translation.
typedef SearchHit = ({
  SearchCorpusResult ayah,
  List<(int, int)> highlights,
  bool arabic,
});

String _plainLatin(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r"[ʿʾ'’`\-]"), '')
    .replaceAll(RegExp('[āáà]'), 'a')
    .replaceAll(RegExp('[īí]'), 'i')
    .replaceAll(RegExp('[ūú]'), 'u')
    .replaceAll(RegExp(r'^(al|an|ar|as|at|ad|az|ash|adh)\s*'), '')
    .replaceAll(RegExp(r'[^a-z0-9]'), '');

/// Reads "18:10", "18 10", "kahf 10", "al-Kahf", "surah kahf ayah 10" or
/// "2:255". Returns null when the text isn't a reference.
QuranRef? parseReference(String query, List<SurahData> surahs) {
  final q = query.trim().toLowerCase();
  final numeric = RegExp(r'^(\d{1,3})\s*[:.\s]\s*(\d{1,3})$').firstMatch(q);
  if (numeric != null) {
    final s = int.parse(numeric[1]!), a = int.parse(numeric[2]!);
    if (s >= 1 &&
        s <= surahs.length &&
        a >= 1 &&
        a <= surahs[s - 1].ayahCount) {
      return (surah: s, ayah: a);
    }
    return null;
  }
  final named = RegExp(
    r"^(?:surah?|sura|surat)?\s*([a-zāīūʿʾ'’\- ]+?)\s*(?:(?:ayah|ayat|verse|aya)\s*)?(\d{1,3})?$",
  ).firstMatch(q);
  if (named == null) return null;
  final key = _plainLatin(named[1]!);
  if (key.length < 3) return null;
  for (final s in surahs) {
    final names = [s.nameTranslit, s.nameEn].map(_plainLatin);
    if (names.any((n) => n == key || (key.length >= 4 && n.startsWith(key)))) {
      final a = named[2] == null ? null : int.parse(named[2]!);
      if (a != null && (a < 1 || a > s.ayahCount)) return null;
      return (surah: s.surah, ayah: a);
    }
  }
  return null;
}

/// Filler words, dropped so a search counts only the words that carry its
/// meaning ("what does the Quran say about patience" → patience).
const _stop = {
  'a',
  'about',
  'allah',
  'an',
  'and',
  'any',
  'are',
  'as',
  'at',
  'ayah',
  'ayat',
  'be',
  'been',
  'by',
  'can',
  'could',
  'did',
  'do',
  'does',
  'find',
  'for',
  'from',
  'god',
  'had',
  'has',
  'have',
  'how',
  'i',
  'in',
  'is',
  'it',
  'its',
  'me',
  'my',
  'of',
  'on',
  'or',
  'please',
  'quran',
  'say',
  'says',
  'should',
  'show',
  'tell',
  'that',
  'the',
  'this',
  'to',
  'verse',
  'verses',
  'was',
  'were',
  'what',
  'when',
  'where',
  'which',
  'who',
  'with',
  'would',
  'you',
  'your',
};

/// A filler word that carries no meaning in a search.
bool isStopWord(String w) => _stop.contains(w.toLowerCase());

/// A simple English word form: "parents" and "parent" meet, as do "believing"
/// and "believe".
String stem(String w) {
  var s = w.toLowerCase();
  for (final end in ['ing', 'ness', 'ed', 'es', 's']) {
    if (s.length > end.length + 3 && s.endsWith(end)) {
      s = s.substring(0, s.length - end.length);
      break;
    }
  }
  return s;
}

final _word = RegExp(r"[A-Za-z]+(?:'[a-z]+)?");
final _arabicLetter = RegExp('[ء-ي]');

/// Arabic without marks, tatweel or alef/hamza/yeh/teh-marbuta variants.
/// Letters only, without alifs, hamzas and spaces, so the imla'i spelling
/// of books meets the Quran pack's («الكتاب» and «الكتب», «يؤوده» and
/// «يئوده»).
String quoteKey(String s) =>
    normaliseArabic(s.replaceAll(RegExp('[ءأإآؤئ]'), ''))
        .replaceAll(RegExp('[^ء-ي]'), '')
        .replaceAll('ا', '');

String normaliseArabic(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if ((r >= 0x064B && r <= 0x065F) || r == 0x0670 || r == 0x0640) continue;
    if (r >= 0x06D6 && r <= 0x06ED) continue;
    b.write(switch (ch) {
      'أ' || 'إ' || 'آ' || 'ٱ' => 'ا',
      'ى' => 'ي',
      'ة' => 'ه',
      'ؤ' => 'و',
      'ئ' => 'ي',
      _ => ch,
    });
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// The searchable Quran, built once from the pack.
class QuranSearchIndex {
  QuranSearchIndex(this.ayat)
    : _arabic = [for (final a in ayat) normaliseArabic(a.clean)],
      _stems = [
        for (final a in ayat)
          {for (final m in _word.allMatches(a.translation ?? '')) stem(m[0]!)},
      ];

  final List<SearchCorpusResult> ayat;
  final List<String> _arabic;
  final List<Set<String>> _stems;

  /// Each surah's letters run together (no alifs, no spaces), with where each
  /// ayah starts: a quote in another spelling is still found across ayat.
  late final _surahText = () {
    final out = <({String text, List<int> starts, List<int> index})>[];
    var buf = StringBuffer();
    var starts = <int>[], index = <int>[];
    for (var i = 0; i < ayat.length; i++) {
      starts.add(buf.length);
      index.add(i);
      buf.write(quoteKey(ayat[i].clean));
      if (i + 1 == ayat.length || ayat[i + 1].surah != ayat[i].surah) {
        out.add((text: buf.toString(), starts: starts, index: index));
        buf = StringBuffer();
        starts = <int>[];
        index = <int>[];
      }
    }
    return out;
  }();

  /// The ayah or consecutive ayat a quote in a book comes from (whole or in
  /// part). A phrase found in several places is linked only where it falls
  /// inside [near] (ayat the same text already quotes); otherwise not at all.
  List<SearchCorpusResult> quoteOf(String quote, {Set<int> near = const {}}) {
    final q = quoteKey(quote);
    if (q.length < 8) return const [];
    final hits = <List<SearchCorpusResult>>[];
    for (final s in _surahText) {
      for (
        var at = s.text.indexOf(q);
        at != -1;
        at = s.text.indexOf(q, at + 1)
      ) {
        final end = at + q.length;
        hits.add([
          for (var k = 0; k < s.starts.length; k++)
            if (s.starts[k] < end &&
                (k + 1 < s.starts.length ? s.starts[k + 1] : s.text.length) >
                    at)
              ayat[s.index[k]],
        ]);
      }
    }
    if (hits.length == 1) return hits.single;
    final inside = hits
        .where((h) => h.every((a) => near.contains(a.ayahId)))
        .toList();
    return inside.length == 1 ? inside.single : const [];
  }

  /// Keyword matches for [query], best first (all words before some words),
  /// at most [limit].
  List<SearchHit> search(String query, {int limit = 40}) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    if (_arabicLetter.hasMatch(q)) {
      final needle = normaliseArabic(q);
      return [
        for (var i = 0; i < ayat.length; i++)
          if (_arabic[i].contains(needle))
            (ayah: ayat[i], highlights: const <(int, int)>[], arabic: true),
      ].take(limit).toList();
    }
    final terms = {
      for (final m in _word.allMatches(q))
        if (!_stop.contains(m[0]!.toLowerCase())) stem(m[0]!),
    };
    if (terms.isEmpty) return const [];
    final scored = <(int, int)>[]; // (matched terms, index)
    for (var i = 0; i < ayat.length; i++) {
      final n = terms.where(_stems[i].contains).length;
      if (n > 0) scored.add((n, i));
    }
    scored.sort((a, b) => b.$1 != a.$1 ? b.$1 - a.$1 : a.$2 - b.$2);
    return [
      for (final (_, i) in scored.take(limit))
        (
          ayah: ayat[i],
          highlights: [
            for (final m in _word.allMatches(ayat[i].translation ?? ''))
              if (terms.contains(stem(m[0]!))) (m.start, m.end),
          ],
          arabic: false,
        ),
    ];
  }
}

final quranSearchIndexProvider = FutureProvider<QuranSearchIndex>((ref) async {
  final db = ref.watch(quranDbProvider);
  if (db == null) throw StateError('Quran pack not ready');
  return QuranSearchIndex(await db.searchCorpus().get());
});

/// The last searches (newest first, at most 8), kept on the phone.
class RecentSearches extends Notifier<List<String>> {
  static const storageKey = 'search.recent';

  @override
  List<String> build() =>
      ref.read(sharedPreferencesProvider).getStringList(storageKey) ?? const [];

  void add(String q) {
    final t = q.trim();
    if (t.isEmpty) return;
    _save(
      [
        t,
        ...state.where((s) => s.toLowerCase() != t.toLowerCase()),
      ].take(8).toList(),
    );
  }

  void remove(String q) => _save(state.where((s) => s != q).toList());

  void _save(List<String> v) {
    state = v;
    ref.read(sharedPreferencesProvider).setStringList(storageKey, v);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(
  RecentSearches.new,
);
