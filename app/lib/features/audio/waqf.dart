/// Pieces of an ayah's audio between its waqf (pause) signs, from the word
/// timings in the pack.
library;

/// A stretch of one ayah's file. Null [end] plays to the end of the file.
typedef AyahPiece = ({int start, int? end});

/// Signs where the recitation pauses: صلى، قلى، م، ج, and the first of a
/// pair of ∴ (one stops at either of the two, not both). Not لا (do not
/// stop) and not the saktah س (a pause without breath).
const _stopSigns = {'ۖ', 'ۗ', 'ۘ', 'ۚ'};
const _pairSign = 'ۛ';

/// Time kept after a word's end before the cut, and before the next word.
const _tail = 250, _lead = 150;

/// The pieces of one ayah: [words] maps word position (1-based, ayah-end
/// marker excluded) to its Uthmani text with its signs; [timings] maps word
/// position to its (start, end) in milliseconds. Returns one whole piece when
/// the ayah has no sign inside it or a timing is missing.
List<AyahPiece> waqfPieces(
  Map<int, String> words,
  Map<int, (int, int)> timings,
) {
  const whole = <AyahPiece>[(start: 0, end: null)];
  if (words.isEmpty) return whole;
  final last = words.keys.reduce((a, b) => a > b ? a : b);
  final stops = <int>[];
  var pairSeen = false;
  for (var p = 1; p < last; p++) {
    final text = words[p] ?? '';
    if (_stopSigns.any(text.contains)) {
      stops.add(p);
    } else if (text.contains(_pairSign)) {
      if (!pairSeen) stops.add(p);
      pairSeen = true;
    }
  }
  if (stops.isEmpty) return whole;
  final pieces = <AyahPiece>[];
  var start = 0;
  for (final p in stops) {
    final word = timings[p], next = timings[p + 1];
    if (word == null || next == null || next.$1 < word.$2) return whole;
    final cut = (word.$2 + _tail).clamp(word.$2, next.$1);
    pieces.add((start: start, end: cut));
    start = (next.$1 - _lead).clamp(cut, next.$1);
  }
  pieces.add((start: start, end: null));
  return pieces;
}
