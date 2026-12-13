import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/community/community_api.dart';
import 'package:tadabr/features/community/community_screen.dart';
import 'package:tadabr/features/community/event_detail.dart';
import 'package:tadabr/features/community/share_event.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

CommunityDraft _draft({
  String title = 'Tafsir of Surah Al-Kahf',
  DateTime? startsOn,
}) {
  return CommunityDraft(
    country: 'United Kingdom',
    title: title,
    type: 'Talk',
    startsOn: startsOn ?? DateTime.now(),
    timeLabel: 'After Maghrib',
    place: 'East London Mosque',
    area: 'London',
    about: 'A Friday tafsir.',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'three reports hide an event, and only the poster can remove it',
    () async {
      final api = MemoryCommunityApi();
      final event = await api.create(
        _draft(),
        device: 'poster-01',
        poster: 'Yusuf A.',
      );
      await expectLater(
        api.report(event.id, device: 'poster-01'),
        throwsA(isA<CommunityException>()),
      );
      await api.report(event.id, device: 'reader-01');
      await api.report(event.id, device: 'reader-01');
      await api.report(event.id, device: 'reader-02');
      expect(
        await api.events(country: 'United Kingdom', device: 'reader-01'),
        hasLength(1),
      );
      await api.report(event.id, device: 'reader-03');
      expect(
        await api.events(country: 'United Kingdom', device: 'reader-01'),
        isEmpty,
      );

      final kept = await api.create(
        _draft(title: 'Youth football'),
        device: 'poster-01',
        poster: 'Yusuf A.',
      );
      await expectLater(
        api.delete(kept.id, device: 'reader-01'),
        throwsA(isA<CommunityException>()),
      );
      await api.delete(kept.id, device: 'poster-01');
      expect(
        await api.events(country: 'United Kingdom', device: 'poster-01'),
        isEmpty,
      );

      final going = await api.create(
        _draft(title: 'Sisters’ halaqa'),
        device: 'poster-01',
        poster: 'Yusuf A.',
      );
      final joined = await api.toggleGoing(going.id, device: 'reader-01');
      expect(joined.going, 1);
      expect(joined.goingByMe, isTrue);
      final left = await api.toggleGoing(going.id, device: 'reader-01');
      expect(left.going, 0);
      expect(left.goingByMe, isFalse);
    },
  );

  test('the same event from another person is kept once and noted', () async {
    final api = MemoryCommunityApi();
    final first = await api.create(
      _draft(),
      device: 'poster-01',
      poster: 'Yusuf A.',
    );
    await expectLater(
      api.create(
        _draft(title: 'Tafsir of Surah al-kahf'),
        device: 'reader-01',
        poster: 'Amina',
      ),
      throwsA(
        isA<CommunityException>()
            .having((error) => error.duplicate, 'duplicate', isTrue)
            .having((error) => error.existing?.id, 'id', first.id),
      ),
    );
    expect(
      await api.events(country: 'United Kingdom', device: 'reader-01'),
      hasLength(1),
    );
    expect((await api.event(first.id, device: 'poster-01')).alsoShared, 1);

    await expectLater(
      api.create(_draft(), device: 'poster-01', poster: 'Yusuf A.'),
      throwsA(
        isA<CommunityException>().having(
          (error) => error.duplicate,
          'duplicate',
          isTrue,
        ),
      ),
    );
    expect((await api.event(first.id, device: 'poster-01')).alsoShared, 1);

    await api.create(
      _draft(title: 'Youth football'),
      device: 'reader-01',
      poster: 'Amina',
    );
    await api.create(
      _draft(startsOn: DateTime.now().add(const Duration(days: 8))),
      device: 'reader-02',
      poster: 'Amina',
    );
    expect(
      await api.events(country: 'United Kingdom', device: 'reader-01'),
      hasLength(3),
    );
  });

  testWidgets('the community list opens an event', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = MemoryCommunityApi();
    await api.create(_draft(), device: 'poster-01', poster: 'Yusuf A.');
    final router = GoRouter(
      initialLocation: '/community',
      routes: [
        GoRoute(
          path: '/community',
          builder: (_, _) => const CommunityScreen(),
          routes: [
            GoRoute(
              path: 'event/:id',
              builder: (_, state) =>
                  EventDetailScreen(id: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          communityApiProvider.overrideWithValue(api),
          communityDeviceProvider.overrideWith((ref) async => 'device-1'),
        ],
        child: MaterialApp.router(
          theme: TadabrTheme.build(Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tafsir of Surah Al-Kahf'), findsOneWidget);
    expect(find.text('Talk'), findsOneWidget);
    expect(find.text('United Kingdom'), findsOneWidget);
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('East London Mosque · London'), findsOneWidget);

    await tester.tap(find.text('Tafsir of Surah Al-Kahf'));
    await tester.pumpAndSettle();
    expect(find.text("I'm going"), findsOneWidget);
    expect(find.text('A Friday tafsir.'), findsOneWidget);
    expect(find.textContaining('Yusuf A.'), findsOneWidget);

    await tester.tap(find.text("I'm going"));
    await tester.pumpAndSettle();
    expect(find.text('Going'), findsOneWidget);
    expect(find.text('1 going'), findsWidgets);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();
    expect(find.text('Private circles are not here yet.'), findsOneWidget);
    expect(find.text('Tafsir of Surah Al-Kahf'), findsNothing);
  });

  testWidgets('posting an event adds it for that country', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = MemoryCommunityApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          communityApiProvider.overrideWithValue(api),
          communityDeviceProvider.overrideWith((ref) async => 'device-1'),
        ],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ShareEventScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Winter coat drive');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Leeds Grand Mosque, Leeds',
    );
    await tester.ensureVisible(find.text('Charity'));
    await tester.tap(find.text('Charity'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add a date'));
    await tester.tap(find.text('Add a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add a time'));
    await tester.tap(find.text('Add a time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After Maghrib'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post event'));
    await tester.pumpAndSettle();

    final listed = await api.events(
      country: 'United Kingdom',
      device: 'device-1',
    );
    expect(listed.single.title, 'Winter coat drive');
    expect(listed.single.type, 'Charity');
    expect(listed.single.place, 'Leeds Grand Mosque');
    expect(listed.single.area, 'Leeds');
    expect(listed.single.timeLabel, 'After Maghrib');
    expect(listed.single.posterName, 'Someone');
    expect(listed.single.mine, isTrue);
  });
}
