import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/features/quran/dk_ayah_text.dart';
import 'package:tadabr/features/quran/mushaf_screen.dart';
import 'package:tadabr/features/quran/reading_settings.dart';
import 'package:tadabr/features/share/share_cards.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

/// Each share card lays out at 1080 × 1920 with no overflow, long text
/// included. With SHARE_CARD_OUT set to a folder, the cards are also written
/// there as PNGs to look at.
void main() {
  setUpAll(() async {
    Future<void> font(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(
          File('assets/fonts/$f').readAsBytes().then(ByteData.sublistView),
        );
      }
      await loader.load();
    }

    await font('DM Serif Display', ['DMSerifDisplay-Regular.ttf']);
    await font('Figtree', ['Figtree-Regular.ttf', 'Figtree-SemiBold.ttf']);
    await font('Scheherazade New', ['ScheherazadeNew-Regular.ttf']);
    await font('IndoPak', ['IndoPak-AlQuranNeo5x3-Arabic.ttf']);
  });

  final out = Platform.environment['SHARE_CARD_OUT'];

  final cards = <String, Widget>{
    'badge': const BadgeShareCard(
      image: 'assets/badges/khatm_earned.png',
      title: 'Khatm',
      how: 'Finish the whole Quran for the first time',
      earned: 'Earned · Dec 10, 2026',
      name: 'Your name',
    ),
    'streak': const StreakShareCard(
      days: 12,
      best: 21,
      week: [true, true, false, true, true, true, null],
      weekLabels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      name: 'Your name',
    ),
    'month': MonthShareCard(
      month: 'Jumada al-Akhirah 1448',
      perDay: [for (var i = 0; i < 30; i++) (i * 7) % 6],
      name: 'Your name',
    ),
    'totals': const TotalsShareCard(
      title: 'All time since',
      when: ['Jumada al-Akhirah 1447', 'January 2025'],
      stats: [
        ('412', 'Quran pages read'),
        ('31h 5m', 'Time reading Quran'),
        ('208 of 604', 'Mushaf covered'),
      ],
      name: 'Your name',
    ),
    'totals_month': const TotalsShareCard(
      title: 'This month',
      when: ['Jumada al-Akhirah 1448', 'November – December 2026'],
      stats: [
        ('75', 'Quran pages read'),
        ('6h 40m', 'Time reading Quran'),
        ('61 of 604', 'Mushaf covered'),
      ],
    ),
    'hadith': const TextShareCard(
      label: 'Hadith',
      arabic:
          'عن أبي أمامة رضي الله عنه قال: سمعت رسول الله صلى الله عليه وسلم '
          'يقول: "اقرءوا القرآن فإنه يأتي يوم القيامة شفيعًا لأصحابه"',
      english:
          'Abu Umamah (May Allah be pleased with him) reported: I heard the '
          'Messenger of Allah (PBUH) saying, "Read the Qur\'an, for it will '
          'come as an intercessor for its reciters on the Day of '
          'Resurrection."',
      reference: 'Riyad as-Salihin 991',
      name: 'Your name',
    ),
  };

  // Community events: a usual one, and one with the longest text a person
  // can type, on each background.
  for (final bg in eventBackgrounds) {
    cards['event_${bg.name}'] = EventShareCard(
      type: 'Talk',
      title: 'Tafsir of Surah Al-Kahf',
      weekday: 'Fri',
      day: '21',
      month: 'Nov',
      date: 'Friday 21 November',
      when: 'After Maghrib · 6:30 pm',
      place: 'Lagos Central Mosque',
      area: 'Lagos Island',
      about:
          'A weekly reflection on Surah Al-Kahf before Jumu’ah. Brothers and '
          'sisters welcome, with a separate sisters’ area. Bring a mushaf if '
          'you have one.',
      background: bg,
    );
  }
  cards['event_long'] = EventShareCard(
    type: 'Charity',
    title: List.filled(4, 'Winter coat drive for families').join(' '),
    weekday: 'Sat',
    day: '29',
    month: 'Nov',
    date: 'Saturday 29 November',
    when: "After Jumu'ah · from 2:00 pm until the coats run out",
    place: List.filled(3, 'Alausa Central Mosque hall').join(' '),
    area: 'Ikeja',
    about: List.filled(
      12,
      'Bring coats, scarves and gloves in good condition.',
    ).join(' '),
  );

  // Ayat from the test pack: a short one and the pack's longest (18:19),
  // drawn in the chosen font with its own text.
  final ayat = {
    'ayah': (id: 2143, ref: 'Al-Kahf 18:3'),
    'ayah_long': (id: 2159, ref: 'Al-Kahf 18:19'),
  };
  for (final font in [QuranFont.digitalKhatt, QuranFont.indoPak]) {
    for (final MapEntry(key: name, value: a) in ayat.entries) {
      cards['${name}_${font.name}'] = Consumer(
        builder: (context, ref, _) {
          final row = ref.watch(ayahByIdProvider(a.id)).value;
          return row == null
              ? const SizedBox()
              : AyahShareCard(
                  reference: a.ref,
                  ayahId: a.id,
                  ayah: row.ayah,
                  arabic: row.textUthmani,
                  translation: List.filled(
                    a.id == 2159 ? 30 : 2,
                    'The translation from the pack goes here.',
                  ).join(' '),
                  name: 'Your name',
                );
        },
      );
    }
  }

  // Three ayat together: the one before and the one after added.
  cards['ayah_three_digitalKhatt'] = Consumer(
    builder: (context, ref, _) {
      final rows = [
        for (final id in [2142, 2143, 2144]) ref.watch(ayahByIdProvider(id)),
      ];
      if (rows.any((r) => r.value == null)) return const SizedBox();
      ShareAyah of(int i) => (
        ayahId: 2142 + i,
        ayah: rows[i].value!.ayah,
        arabic: rows[i].value!.textUthmani,
        translation: 'The translation of ayah ${rows[i].value!.ayah}.',
      );
      final mid = of(1);
      return AyahShareCard(
        reference: 'Al-Kahf 18:2–4',
        ayahId: mid.ayahId,
        ayah: mid.ayah,
        arabic: mid.arabic,
        translation: mid.translation,
        before: [of(0)],
        after: [of(2)],
        background: ShareBackground.mosqueNight,
      );
    },
  );

  // The ayah card on each background drawn in Figma.
  for (final bg in ayahBackgrounds.skip(1)) {
    cards['ayah_${bg.name}_digitalKhatt'] = Consumer(
      builder: (context, ref, _) {
        final row = ref.watch(ayahByIdProvider(2143)).value;
        return row == null
            ? const SizedBox()
            : AyahShareCard(
                reference: 'Al-Kahf 18:3',
                ayahId: 2143,
                ayah: row.ayah,
                arabic: row.textUthmani,
                translation: 'The translation from the pack goes here.',
                name: 'Your name',
                background: bg,
              );
      },
    );
  }

  // The hadith card on every other background (photos with credits).
  for (final bg in textBackgrounds.skip(1)) {
    cards['hadith_${bg.name}'] = TextShareCard(
      label: 'Hadith',
      arabic: 'اقرءوا القرآن فإنه يأتي يوم القيامة شفيعًا لأصحابه',
      english:
          'Read the Qur\'an, for it will come as an intercessor for its '
          'reciters on the Day of Resurrection.',
      reference: 'Riyad as-Salihin 991',
      name: 'Your name',
      background: bg,
    );
  }

  for (final MapEntry(key: name, value: card) in cards.entries) {
    testWidgets('share card: $name fits 1080 × 1920', (tester) async {
      tester.view.physicalSize = shareCardSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final font = name.endsWith('indoPak')
          ? QuranFont.indoPak
          : QuranFont.digitalKhatt;
      SharedPreferences.setMockInitialValues({
        ReadingSettingsNotifier.storageKey: jsonEncode(
          ReadingSettings(font: font).toJson(),
        ),
      });
      final prefs = await SharedPreferences.getInstance();
      final quran = QuranPackDb(
        NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
      );
      addTearDown(quran.close);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          quranDbProvider.overrideWithValue(quran),
          dkShaperProvider.overrideWith(
            (ref) => DkShaper.fromFile(
              'packages/dk_mushaf/assets/fonts/digitalkhatt.otf',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      if (name.startsWith('ayah')) {
        await tester.runAsync(() async {
          await container.read(dkShaperProvider.future);
          await container.read(dkAyahTextsProvider.future);
          await container.read(scriptTextsProvider('indopak').future);
          for (final a in ayat.values) {
            await container.read(ayahByIdProvider(a.id).future);
          }
        });
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(key: key, child: card),
          ),
        ),
      );
      // Images decode off the test clock.
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      // Drawn backgrounds load off the test clock too.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (name.startsWith('ayah')) {
        // Each font with its own text: DigitalKhatt by its engine, IndoPak
        // as text.
        expect(
          find.byType(DkAyahText),
          font != QuranFont.digitalKhatt
              ? findsNothing
              : name.contains('three')
              ? findsNWidgets(3)
              : findsOneWidget,
        );
        if (font == QuranFont.indoPak) {
          final texts = container
              .read(scriptTextsProvider('indopak'))
              .requireValue;
          expect(
            find.text(texts[ayat[name.split('_indoPak').first]!.id]!),
            findsOneWidget,
          );
        }
      }
      if (out == null) return;
      await tester.runAsync(() async {
        final render =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await render.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$out/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
      });
    });
  }

  testWidgets('share sheet: swiping changes the background', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Widget page(String label) => (ColoredBox(
      color: const Color(0xFF3B318F),
      child: SizedBox.fromSize(
        size: shareCardSize,
        child: Center(
          child: Text(label, style: const TextStyle(fontSize: 120)),
        ),
      ),
    ));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showShareCard(
                context,
                card: (_) => page('first'),
                more: [(_) => page('second')],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);
    // The next background shows at the edge before it is swiped to.
    expect(find.text('second'), findsOneWidget);
    expect(tester.getCenter(find.text('second')).dx, greaterThan(500));
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    // Now in the middle, with the first at the edge.
    expect(tester.getCenter(find.text('second')).dx, closeTo(400, 20));
    expect(tester.getCenter(find.text('first')).dx, lessThan(300));
  });

  testWidgets('ayah share: the verse before and after, not the name', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final seen = <ShareChoice>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAyahShareCard(
                context,
                hasBefore: true,
                hasAfter: true,
                cards: [
                  (c) {
                    seen.add(c);
                    return SizedBox.fromSize(size: shareCardSize);
                  },
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Show my name'), findsNothing);
    await tester.tap(find.text('Previous verse'));
    await tester.pumpAndSettle();
    expect(seen.last, (name: null, before: true, after: false));
    await tester.tap(find.text('Next verse'));
    await tester.pumpAndSettle();
    expect(seen.last, (name: null, before: true, after: true));
  });
}
