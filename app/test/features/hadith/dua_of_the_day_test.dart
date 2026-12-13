import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/hadith/hadith_pack_db.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/hadith/dua_of_the_day.dart';
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

void main() {
  final out = Platform.environment['DUA_OUT'];
  final pack = out == null
      ? 'test/fixtures/packs/hadith-sunnah-v1.sqlite'
      : '../catalog/dist/hadith-sunnah-v1.sqlite';

  test('one a day, in turn', () {
    expect(duasForAnyDay.toSet().length, duasForAnyDay.length);
    final a = duaOfDay(DateTime(2026, 12, 13));
    expect(duaOfDay(DateTime(2026, 12, 13, 23)), a);
    expect(duaOfDay(DateTime(2026, 12, 14)), isNot(a));
  });

  testWidgets('opens once a day; Bismillah closes it', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = HadithPackDb(NativeDatabase(File(pack)));
    addTearDown(db.close);
    final day = DateTime(2026, 12, 13, 8);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    if (out != null) {
      await tester.runAsync(() async {
        for (final (family, file) in [
          ('Figtree', 'Figtree-Regular.ttf'),
          ('DM Serif Display', 'DMSerifDisplay-Regular.ttf'),
          ('Scheherazade New', 'ScheherazadeNew-Regular.ttf'),
        ]) {
          final bytes = File('assets/fonts/$file').readAsBytesSync();
          await (FontLoader(
            family,
          )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
        }
      });
    }
    final key = GlobalKey();
    late WidgetRef ref;
    late BuildContext home;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => day),
          hadithDbProvider.overrideWithValue(db),
          quranDbProvider.overrideWithValue(null),
          // The fixture pack has only a few duas.
          if (out == null)
            dailyDuaProvider.overrideWith(
              (ref, n) async => DailyDuaData(
                n: n,
                ord: 1,
                occasionId: 27,
                introEn: '',
                translit: 'translit',
                translation: 'translation',
                reference: '',
                sourceId: '',
              ),
            ),
        ],
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: TadabrTheme.build(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Consumer(
              builder: (c, r, _) {
                home = c;
                ref = r;
                return const Scaffold(body: Text('home'));
              },
            ),
          ),
        ),
      ),
    );
    var shown = showDuaOfDayOnce(home, ref);
    await tester.pumpAndSettle();
    expect(find.text('Dua of the day'), findsOneWidget);
    if (out != null) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final png = await (await box.toImage(
          pixelRatio: 1.5,
        )).toByteData(format: ui.ImageByteFormat.png);
        File('$out/dua.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
    await tester.tap(find.text('Bismillah'));
    await tester.pumpAndSettle();
    expect(await shown, isTrue);
    expect(find.text('Dua of the day'), findsNothing);
    // Not again today.
    shown = showDuaOfDayOnce(home, ref);
    await tester.pumpAndSettle();
    expect(await shown, isFalse);
  });
}
