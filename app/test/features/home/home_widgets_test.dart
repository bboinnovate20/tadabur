import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/hadith/hadith_pack_db.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/features/goals/reminder_texts.dart';
import 'package:tadabr/features/hadith/dua_of_the_day.dart';
import 'package:tadabr/features/hadith/hadith_detail.dart';
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/home_widgets/home_widgets.dart';

void main() {
  test('the content for the widgets', () {
    final json =
        jsonDecode(
              widgetsJson(
                today: DateTime(2026, 12, 13),
                goals: const [
                  (
                    name: 'Read the Quran',
                    label: '2 of 5 pages',
                    zero: '0 of 5 pages',
                    done: false,
                    weekly: false,
                  ),
                ],
                hadith: const [
                  (arabic: 'ا', english: 'One', reference: 'R 1', route: '/r'),
                ],
                duas: const [],
              ),
            )
            as Map<String, dynamic>;
    final goals = json['goals'] as Map<String, dynamic>;
    expect(goals['day'], '2026-12-13');
    expect((goals['items'] as List).single, containsPair('label', '2 of 5 pages'));
    expect((json['hadith'] as List).single, containsPair('route', '/r'));
  });

  // The full packs, where this machine has built them.
  const dist = '../catalog/dist';
  final hasPacks = File('$dist/hadith-sunnah-v1.sqlite').existsSync();

  test('every text listed is in the packs', skip: !hasPacks, () async {
    final hadith = HadithPackDb(
      NativeDatabase(File('$dist/hadith-sunnah-v1.sqlite')),
    );
    final quran = QuranPackDb(
      NativeDatabase(File('$dist/quran-v1.sqlite')),
    );
    final c = ProviderContainer(
      overrides: [
        hadithDbProvider.overrideWithValue(hadith),
        quranDbProvider.overrideWithValue(quran),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await hadith.close();
      await quran.close();
    });
    c
      ..listen(widgetHadithProvider, (_, _) {})
      ..listen(widgetDuasProvider, (_, _) {})
      ..listen(reminderTextsProvider, (_, _) {});
    final forty = await c.read(widgetHadithProvider.future);
    expect(forty, hasLength(hadithOfDayCount));
    expect(forty.map((h) => h.english), everyElement(isNotEmpty));
    final duas = await c.read(widgetDuasProvider.future);
    expect(duas, hasLength(duasForAnyDay.length));
    // The widget and the app's own card agree on the day.
    final day = DateTime(2026, 12, 13);
    expect(
      duas[dayNumber(day) % duas.length].route,
      '/hadith/daily/dua/${duaOfDay(day)}',
    );

    final texts = await c.read(reminderTextsProvider.future);
    expect(texts.routine, hasLength(readingVerses.length));
    for (final MapEntry(key: p, value: list) in texts.prayer.entries) {
      expect(
        list,
        hasLength(
          prayerVerses.length +
              prayerHadith.length +
              (hadithOfPrayer[p]?.length ?? 0),
        ),
      );
    }
    if (Platform.environment['TEXTS_OUT'] case final out?) {
      File(out).writeAsStringSync(
        [
          for (final t in texts.routine) '${t.reference}: ${t.english}',
          '---',
          for (final t in texts.prayer.values.expand((x) => x).toSet())
            '${t.reference}: ${t.english}',
        ].join('\n'),
      );
    }
  });
}
