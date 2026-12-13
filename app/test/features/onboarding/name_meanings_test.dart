import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/features/onboarding/name_meaning/name_meanings.dart';

void main() {
  test('spelling variants meet on one key', () {
    final groups = {
      'aisha': [
        'Aisha',
        'Aishah',
        'Aishat',
        'Aishatu',
        "A'isha",
        'Aïsha',
        ' aisha ',
      ],
      'ibrahim': ['Ibrahim', 'Ibraheem', 'Ibraaheem', 'IBRAHIM'],
      'ibrohim': ['Ibrohim', 'Ibroheem'],
      'yusuf': ['Yusuf', 'Yousuf', 'Yoosuf'],
      'fatima': ['Fatima', 'Fatimah', 'Faatimah', 'Fatimat'],
    };
    for (final MapEntry(:key, :value) in groups.entries) {
      for (final v in value) {
        expect(normaliseName(v), key, reason: v);
      }
    }
  });

  test('short names keep their ending', () {
    // Too short to be a feminine ending (e.g. "Sa'at" stays itself).
    expect(normaliseName('Bat'), 'bat');
  });

  final list = NameDirectory(
    ReviewedName.parse({
      'names': [
        {
          'spellings': ['Ibrahim', 'Ibrohim'],
          'arabic': 'إبراهيم',
          'meaning': 'test',
          'bearers': [
            {
              'name': 'B',
              'note': 'n',
              'source': '[x](https://shamela.ws/book/1/1)',
            },
          ],
          'sources': ['s'],
          'checked_by': 'reviewer',
        },
        {
          'spellings': ['Draft'],
          'arabic': 'x',
          'meaning': 'unchecked drafts are ignored',
        },
      ],
    }),
  );

  test('looks up any listed or automatic spelling', () {
    for (final n in [
      'Ibrahim',
      'Ibraheem',
      'Ibrohim',
      'Ibroheem',
      ' ibrahim ',
    ]) {
      expect(list.lookUp(n)?.arabic, 'إبراهيم', reason: n);
    }
    expect(
      list.lookUp('Ibrahim')!.bearers.single.source,
      contains('shamela.ws'),
    );
  });

  test('unknown names and unchecked drafts are not found', () {
    expect(list.lookUp('Zainab'), isNull);
    expect(list.lookUp('Draft'), isNull);
    expect(list.lookUp('  '), isNull);
  });

  test('the shipped list parses', () {
    final json = jsonDecode(
      File('assets/fixtures/names.json').readAsStringSync(),
    );
    expect(
      () => ReviewedName.parse(json as Map<String, dynamic>),
      returnsNormally,
    );
  });
}
