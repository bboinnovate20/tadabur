import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/features/scan/ayah_finder.dart';

void main() {
  // A made-up Quran: 3 surahs of 6 ayat, each ayah 12–40 random units.
  final rng = Random(7);
  final units = <(int, int), List<int>>{
    for (var s = 1; s <= 3; s++)
      for (var a = 1; a <= 6; a++)
        (s, a): List.generate(12 + rng.nextInt(29), (_) => 2 + rng.nextInt(60)),
  };
  final finder = AyahFinder(units);

  test('a whole ayah recited is found', () {
    expect(finder.find(units[(2, 4)]!), (surah: 2, from: 4, to: 4));
  });

  test('ayat recited in a row are one range', () {
    final heard = [...units[(3, 2)]!, ...units[(3, 3)]!, ...units[(3, 4)]!];
    expect(finder.find(heard), (surah: 3, from: 2, to: 4));
  });

  test('a few misheard units still find the ayah', () {
    final heard = [...units[(1, 5)]!];
    for (var i = 3; i < heard.length; i += 9) {
      heard[i] = 99; // a unit the ayah does not have
    }
    expect(finder.find(heard)?.surah, 1);
    expect(finder.find(heard)?.from, 5);
  });

  test('the second half of a long ayah is enough', () {
    final u = units.values.reduce((a, b) => a.length >= b.length ? a : b);
    final ref = units.entries.firstWhere((e) => identical(e.value, u)).key;
    final heard = u.sublist(u.length ~/ 2);
    expect(finder.find(heard), (surah: ref.$1, from: ref.$2, to: ref.$2));
  });

  test('sounds from no ayah find nothing', () {
    expect(finder.find([for (var i = 0; i < 40; i++) 70 + i % 7]), isNull);
    expect(finder.find(const []), isNull);
  });
}
