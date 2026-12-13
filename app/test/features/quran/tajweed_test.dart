import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart' hide TajweedRule;
import 'package:tadabr/features/quran/reading_settings.dart';
import 'package:tadabr/features/quran/tajweed.dart';
import 'package:tadabr/features/quran/tajweed_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('runs: narrowest rule colours a letter; same rules merge', () {
    const ghunnah = TajweedRule.ghunnah, idgham = TajweedRule.silent;
    final runs = tajweedRuns('abcdef', [
      (start: 0, end: 3, rule: ghunnah),
      (start: 0, end: 4, rule: idgham),
      (start: 5, end: 6, rule: ghunnah),
    ]);
    expect(runs.map((r) => r.text).join(), 'abcdef');
    expect(runs.map((r) => '${r.text}:${r.rules}'), [
      'abc:${[ghunnah, idgham]}',
      'd:${[idgham]}',
      'e:[]',
      'f:${[ghunnah]}',
    ]);
  });

  test(
    'every Quran Foundation rule in the pack belongs to a key entry',
    () async {
      final db = QuranPackDb(
        NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
      );
      addTearDown(db.close);
      final names = [for (final r in await db.tajweedRules().get()) r.name];
      expect(names, hasLength(18));
      for (final n in names) {
        final rule = TajweedRule.ofQuranFoundation(n);
        expect(rule, isNotNull, reason: n);
        expect(TajweedRule.values, contains(rule));
      }
    },
  );

  test('Quran.com colours for each theme; engine colours map to rules', () {
    expect(TajweedRule.values, hasLength(8));
    expect(
      TajweedRule.ghunnah.colour(ReaderTheme.light),
      const Color(0xFF09B000),
    );
    expect(
      TajweedRule.ghunnah.colour(ReaderTheme.dark),
      const Color(0xFF26B55D),
    );
    expect(
      TajweedRule.qalqalah.colour(ReaderTheme.sepia),
      const Color(0xFF00B4E0),
    );
  });

  test('DigitalKhatt colours map back to the key', () {
    for (final r in TajweedRule.values) {
      expect(TajweedRule.ofDigitalKhatt(r.engine), r);
    }
    expect(TajweedRule.ofDigitalKhatt(0x123456), isNull);
  });

  test('every key entry has a bundled example clip', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final examples = await container.read(tajweedExamplesProvider.future);
    for (final r in TajweedRule.values) {
      final ex = examples[r];
      expect(ex, isNotNull, reason: r.name);
      expect(
        (await rootBundle.load(ex!.clip)).lengthInBytes,
        greaterThan(1000),
      );
      expect(ex.text, isNotEmpty);
    }
  });

  testWidgets('a tap on a coloured letter reports its rules', (tester) async {
    List<TajweedRule>? tapped;
    const text = 'إِن لَّمْ يُؤْمِنُوا۟';
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: SizedBox(
            width: 400,
            child: TajweedText(
              text: text,
              end: '',
              spans: const [(start: 0, end: 4, rule: TajweedRule.silent)],
              style: const TextStyle(fontSize: 30),
              endColour: const Color(0xFF000000),
              theme: ReaderTheme.sepia,
              onTapRules: (r) => tapped = r,
            ),
          ),
        ),
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    Offset centreOf(int start, int end) {
      final box = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: end),
          )
          .first;
      return paragraph.localToGlobal(box.toRect().center);
    }

    await tester.tapAt(centreOf(0, 3)); // إِن
    expect(tapped, [TajweedRule.silent]);
    tapped = null;
    await tester.tapAt(centreOf(text.indexOf('يُ'), text.length)); // plain
    expect(tapped, isNull);
  });
}
