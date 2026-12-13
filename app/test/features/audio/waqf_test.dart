import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/features/audio/waqf.dart';

void main() {
  // 2:2 as in the pack: ∴ on رَيْبَ and on فِيهِ, al-Husary's timings.
  const words = {
    1: 'ذَٰلِكَ',
    2: 'ٱلْكِتَـٰبُ',
    3: 'لَا',
    4: 'رَيْبَ ۛ',
    5: 'فِيهِ ۛ',
    6: 'هُدًى',
    7: 'لِّلْمُتَّقِينَ',
  };
  const timings = {
    1: (1310, 2070),
    2: (2080, 3290),
    3: (3300, 3740),
    4: (3750, 6100),
    5: (7300, 7860),
    6: (7870, 8390),
    7: (8400, 11730),
  };

  test('cuts at the first of a ∴ pair only, keeping the breath', () {
    expect(waqfPieces(words, timings), [
      (start: 0, end: 6350),
      (start: 7150, end: null),
    ]);
  });

  test('stops at صلى، قلى، م، ج; not at لا or the saktah', () {
    String w(String sign) => 'كلمة $sign';
    final t = {1: (0, 1000), 2: (1200, 2000), 3: (2100, 3000)};
    for (final sign in ['ۖ', 'ۗ', 'ۘ', 'ۚ']) {
      expect(waqfPieces({1: w(sign), 2: 'ب', 3: 'ج'}, t), hasLength(2));
    }
    for (final sign in ['ۙ', 'ۜ']) {
      expect(waqfPieces({1: w(sign), 2: 'ب', 3: 'ج'}, t), hasLength(1));
    }
  });

  test('a sign on the last word, or a missing timing: the ayah is whole', () {
    expect(waqfPieces({1: 'ا', 2: 'ب ۖ'}, {1: (0, 1), 2: (2, 3)}), [
      (start: 0, end: null),
    ]);
    expect(waqfPieces({1: 'ا ۖ', 2: 'ب'}, {1: (0, 1)}), [
      (start: 0, end: null),
    ]);
  });
}
