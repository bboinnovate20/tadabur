import 'dart:io';
import 'dart:typed_data' show ByteData;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/home/widgets/ramadan_card.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

/// Renders each state to PNG when RAMADAN_CARD_OUT is set (for a look).
final _out = Platform.environment['RAMADAN_CARD_OUT'];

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
  });

  group('season', () {
    test('Rajab and Shaban count the days to 1 Ramadan', () {
      final s = ramadanSeason(DateTime(2026, 12, 11, 9))!;
      expect(s.during, isFalse);
      expect(s.year, 1448);
      expect(s.start, DateTime(2027, 2, 8));
      expect(s.daysLeft, 59);
    });

    test('in Ramadan: the day of the month', () {
      final s = ramadanSeason(DateTime(2027, 2, 19, 15))!;
      expect(s.during, isTrue);
      expect(s.day, 12);
      expect(s.length, 29);
    });

    test('hidden the rest of the year', () {
      expect(ramadanSeason(DateTime(2027, 3, 20)), isNull); // Shawwal
      expect(ramadanSeason(DateTime(2026, 11, 1)), isNull); // Jumada
    });
  });

  Future<void> pump(
    WidgetTester tester,
    DateTime now, {
    PrayerLocation? where,
    required String name,
  }) async {
    tester.view.physicalSize = const Size(390, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          prayerLocationProvider.overrideWithBuild((ref, _) => where),
        ],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: RamadanCard(now: now),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The crescent (SVG) loads off the test clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    if (_out == null) return;
    await tester.runAsync(() async {
      final render =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_out/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('before: the days until Ramadan and the expected date', (
    tester,
  ) async {
    await pump(tester, DateTime(2026, 12, 11, 9), name: 'before');
    expect(find.text('RAMADAN 1448'), findsOneWidget);
    expect(find.text('59'), findsOneWidget);
    expect(find.text('days until Ramadan'), findsOneWidget);
    expect(find.text('Expected Monday 8 February'), findsOneWidget);
  });

  testWidgets('the last day of Shaban: begins tonight', (tester) async {
    await pump(tester, DateTime(2027, 2, 7, 9), name: 'tonight');
    expect(find.text('Begins tonight'), findsOneWidget);
  });

  testWidgets('during: the day, suhoor and iftar, the next one counted', (
    tester,
  ) async {
    await pump(
      tester,
      DateTime(2027, 2, 19, 15),
      where: (lat: 51.5, lng: -0.12),
      name: 'during',
    );
    expect(find.text('Day 12 of 29'), findsOneWidget);
    expect(find.text('Suhoor ends'), findsOneWidget);
    expect(find.text('Iftar'), findsOneWidget);
    expect(find.textContaining('in '), findsOneWidget);
  });

  testWidgets('the last ten nights are named', (tester) async {
    await pump(
      tester,
      DateTime(2027, 3, 1, 21),
      where: (lat: 51.5, lng: -0.12),
      name: 'last_ten',
    );
    expect(find.text('The last ten nights'), findsOneWidget);
  });
}
