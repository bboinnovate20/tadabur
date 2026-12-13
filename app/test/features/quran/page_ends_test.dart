import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_providers.dart';

void main() {
  test('a page ends after the last ayah completed on it', () {
    // Ayat 1–3 on page 10; ayah 4 starts on 10 and runs on (5 starts on 11,
    // line 4); 5–6 on 11; the next surah starts on 12.
    final ends = pageEnds([
      (2, 1, 10, 2),
      (2, 2, 10, 6),
      (2, 3, 10, 9),
      (2, 4, 10, 14),
      (2, 5, 11, 4),
      (2, 6, 11, 10),
      (3, 1, 12, 3),
    ]);
    expect(ends, {3: 10, 6: 11});
  });

  test('an ayah ending at the foot of a page ends it', () {
    final ends = pageEnds([(2, 1, 10, 13), (2, 2, 11, 1), (2, 3, 11, 5)]);
    expect(ends, {1: 10, 3: 11});
  });
}
