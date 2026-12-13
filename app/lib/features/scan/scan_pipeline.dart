import '../../data/quran/quran_providers.dart' show SearchCorpusResult;
import '../search/quran_search.dart' show normaliseArabic;

/// Scan, audio (notes/scan-design.md): the parts that don't depend on the
/// speech engine. The engine transcribes in English first; the parts that are
/// Arabic quotes are re-read with Arabic forced; this file decides which parts
/// those are, finds the ayat the Arabic quotes, and reads spoken references.

/// A transcript segment, times in seconds from the start of the recording.
typedef Segment = ({double start, double end, String text});

/// Words an English transcript shows when the speaker is actually quoting
/// Arabic: Whisper writes the Arabic in Latin letters ("haddathana", "qala",
/// "Allahumma inni zalamtu nafsi").
const _arabicCues = {
  'haddathana',
  'hadathana',
  'akhbarana',
  'akhbarani',
  'qala',
  'kala',
  'qal',
  'allahumma',
  'rabbana',
  'bismillah',
  'inna',
  'innaka',
  'anta',
  'wa',
  'la',
  'min',
  'ala',
  'ila',
  'fi',
  'li',
  'ya',
  'an',
  'anhu',
  'anha',
  'qul',
  'sallallahu',
  'alaihi',
  'alayhi',
  'wasallam',
  'rasulullah',
  'nabi',
  'subhanallah',
  'alhamdulillah',
  'innahu',
  'lahu',
  'lana',
  'alaykum',
  'ibn',
  'bin',
  'abi',
  'abu',
  'yawm',
  'qalu',
  'kana',
  'kuntu',
  'faqala',
}; // fmt: skip

/// English words that rule a segment out: real English sentences contain them.
const _english = {
  'the',
  'and',
  'is',
  'are',
  'was',
  'that',
  'this',
  'you',
  'we',
  'they',
  'what',
  'when',
  'which',
  'have',
  'has',
  'not',
  'but',
  'so',
  'it',
  'of',
  'to',
  'he',
  'she',
  'his',
  'her',
  'for',
  'with',
  'will',
  'can',
  'if',
}; // fmt: skip

/// How much of [text] looks like Arabic written in Latin letters (0–1).
double arabicScore(String text) {
  final words = RegExp(r"[a-zA-Z'’-]+")
      .allMatches(text.toLowerCase())
      .map((m) => m[0]!.replaceAll(RegExp(r"['’-]"), ''))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.length < 3) return 0;
  var cue = 0, eng = 0;
  for (final w in words) {
    if (_arabicCues.contains(w) || w.startsWith('al') && w.length > 4) cue++;
    if (_english.contains(w)) eng++;
  }
  return ((cue - eng) / words.length).clamp(0.0, 1.0);
}

/// The time ranges worth re-reading in Arabic: segments that look like Arabic
/// quotes, merged when close together, padded so no word is cut.
List<({double start, double end})> arabicRanges(
  List<Segment> english, {
  double threshold = 0.25,
  double pad = 0.6,
  double join = 2.0,
}) {
  final out = <({double start, double end})>[];
  for (final s in english) {
    if (arabicScore(s.text) < threshold) continue;
    final start = (s.start - pad).clamp(0.0, double.infinity);
    final end = s.end + pad;
    if (out.isNotEmpty && start - out.last.end <= join) {
      out[out.length - 1] = (start: out.last.start, end: end);
    } else {
      out.add((start: start, end: end));
    }
  }
  return out;
}

/// One ayah found in the recording.
typedef QuranMatch = ({
  SearchCorpusResult ayah,
  double at,
  int matched, // three-word runs of the ayah heard
  int total, // three-word runs in the ayah
});

/// Finds ayat in imperfect Arabic transcripts: each ayah is cut into
/// overlapping three-word runs (diacritics ignored); an ayah counts as quoted
/// when enough of its runs were heard. Short ayat need all their words;
/// long ones half their runs, since speakers often quote part of an ayah.
class QuranQuoteFinder {
  QuranQuoteFinder(this.ayat) {
    for (var i = 0; i < ayat.length; i++) {
      final runs = _runs(normaliseArabic(ayat[i].clean));
      _total.add(runs.length);
      for (final r in runs) {
        (_index[r] ??= {}).add(i);
      }
    }
  }

  final List<SearchCorpusResult> ayat;
  final _index = <String, Set<int>>{};
  final _total = <int>[];

  static List<String> _words(String s) => s
      .replaceAll(RegExp(r'[^ء-ي ]'), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w.replaceFirst(RegExp(r'^ال'), ''))
      .toList();

  static Set<String> _runs(String s) {
    final w = _words(s);
    return {
      for (var i = 0; i + 2 < w.length; i++) '${w[i]} ${w[i + 1]} ${w[i + 2]}',
    };
  }

  /// Ayat quoted in [segments] (Arabic transcripts), best first, each once.
  List<QuranMatch> find(List<Segment> segments) {
    final best = <int, QuranMatch>{};
    for (final s in segments) {
      final heard = _runs(normaliseArabic(s.text));
      final hits = <int, int>{};
      for (final r in heard) {
        for (final i in _index[r] ?? const <int>{}) {
          hits[i] = (hits[i] ?? 0) + 1;
        }
      }
      hits.forEach((i, n) {
        final total = _total[i];
        final enough = total <= 2 ? n == total : n >= 2 && n * 2 >= total;
        if (!enough) return;
        final m = (ayah: ayat[i], at: s.start, matched: n, total: total);
        final prev = best[i];
        if (prev == null || n > prev.matched) best[i] = m;
      });
    }
    final out = best.values.toList()
      ..sort(
        (a, b) =>
            a.at != b.at ? a.at.compareTo(b.at) : a.ayah.ayahId - b.ayah.ayahId,
      );
    return out;
  }
}

/// A reference said aloud ("hadith 731", "Surah al-Kahf ayah 10").
typedef SpokenRef = ({String kind, String label, double at});

final _hadithRef = RegExp(
  r'\bhadith(?:s)?\s+(?:number\s+)?(\d{1,5})\b',
  caseSensitive: false,
);
final _ayahRef = RegExp(
  r'\b(?:surah|surat|sura)\s+([a-z\-’ʿ]+(?:\s[a-z\-’ʿ]+)?)\s*,?\s*(?:ayah|verse|aya)\s+(\d{1,3})\b',
  caseSensitive: false,
);

/// References spoken in the English transcript, in order, each once.
List<SpokenRef> spokenReferences(List<Segment> english) {
  final seen = <String>{};
  final out = <SpokenRef>[];
  for (final s in english) {
    for (final m in _hadithRef.allMatches(s.text)) {
      final label = 'Hadith ${m[1]}';
      if (seen.add(label)) out.add((kind: 'hadith', label: label, at: s.start));
    }
    for (final m in _ayahRef.allMatches(s.text)) {
      final label = 'Surah ${m[1]} ${m[2]}';
      if (seen.add(label.toLowerCase())) {
        out.add((kind: 'ayah', label: label, at: s.start));
      }
    }
  }
  return out;
}
