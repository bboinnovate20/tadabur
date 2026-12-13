/// How catalog Quran text is drawn on screen. The stored text is never changed.
///
/// Quran.com encodes iqlab/ikhfa on tanween as tanween + small meem
/// (e.g. رَسُولٌۢ = U+064C U+06E2) and relies on its own fonts to draw one
/// haraka with the meem. Scheherazade New draws both marks, so the printed
/// mushaf's form (one haraka plus the small meem) is restored here. Approved by
/// the user on 23 Nov 2026 (rule E3, `notes/mushaf-text-differences.md`).
library;

const _tanweenToHaraka = {
  'ً': 'َ', // fathatan → fatha
  'ٌ': 'ُ', // dammatan → damma
  'ٍ': 'ِ', // kasratan → kasra
};
const _marks = 'ؐ-ًؚ-ٰٟۖ-ۭ';
final _tanweenBeforeMeem = RegExp('([ً-ٍ])([$_marks]*?[ۭۢ])');
final _meemBeforeTanween = RegExp('([ۭۢ][$_marks]*?)([ً-ٍ])');

/// A space before a pause mark (ۖ ۗ ۘ ۙ ۚ ۛ ۜ, e.g. صلے): the mark is stored
/// as its own word, so a plain space would let it wrap to the next line.
final _spaceBeforePause = RegExp(' (?=[ۖ-ۜ])');

/// [uthmani] as it should look: tanween with a small meem becomes its haraka,
/// and pause marks stay on the line of the word before them (a no-break
/// space, as in print).
String quranForDisplay(String uthmani) => uthmani
    .replaceAllMapped(
      _tanweenBeforeMeem,
      (m) => '${_tanweenToHaraka[m[1]]}${m[2]}',
    )
    .replaceAllMapped(
      _meemBeforeTanween,
      (m) => '${m[1]}${_tanweenToHaraka[m[2]]}',
    )
    .replaceAll(_spaceBeforePause, '\u00A0');
