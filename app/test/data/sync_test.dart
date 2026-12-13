import 'package:drift/drift.dart'
    show DatabaseConnection, InsertMode, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/sync/sync_api.dart';
import 'package:tadabr/data/sync/sync_store.dart';
import 'package:tadabr/data/user/user_db.dart';
import 'package:tadabr/data/user/user_providers.dart';

import '../helpers/fake_sync_server.dart';

class Phone {
  Phone(this.db, this.prefs, String device)
    : store = SyncStore(db, prefs, device);
  final UserDb db;
  final SharedPreferences prefs;
  final SyncStore store;
  var cursor = 0;
  var first = true;

  Future<void> sync(FakeServer server, int now) async {
    await runSync(
      api: server,
      store: store,
      token: 't',
      cursor: cursor,
      first: first,
      now: () => now,
      saveCursor: (c) => cursor = c,
    );
    first = false;
  }
}

Future<Phone> phone(
  String device, [
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final db = UserDb(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  return Phone(db, p, device);
}

Future<void> read(UserDb db, String day, int page, int seconds) => db
    .into(db.readingLog)
    .insert(
      ReadingLogCompanion.insert(
        day: day,
        hour: 6,
        page: page,
        seconds: seconds,
      ),
    );

Future<void> goal(UserDb db, String kind, int amount) => db
    .into(db.userGoals)
    .insert(
      UserGoalsCompanion.insert(
        kind: kind,
        measure: 'pages',
        amount: amount,
        startDay: '2026-12-01',
      ),
      mode: InsertMode.insertOrReplace,
    );

void main() {
  // Each test has two phones, so two databases at once.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'a second phone gets the account: goals, cards, bookmarks, reading',
    () async {
      final server = FakeServer();
      final a = await phone('phone-a', {
        'memorise.method': 'pageInThree',
        'home.activity': '{"2026-12-01":["readQuran"]}',
      });
      await goal(a.db, 'quran', 10);
      await toggleAyahBookmark(a.db, 255);
      final card = await a.db
          .into(a.db.duaCards)
          .insert(
            DuaCardsCompanion.insert(
              name: 'Morning',
              createdAt: DateTime(2026),
            ),
          );
      await a.db
          .into(a.db.duaCardItems)
          .insert(
            DuaCardItemsCompanion.insert(
              card: card,
              position: 0,
              kind: 'daily',
              ref: const Value('1'),
            ),
          );
      await goal(a.db, 'card:$card', 1);
      await read(a.db, '2026-12-01', 5, 120);
      await a.sync(server, 1000);

      // B finished onboarding: its own default goal, its own day.
      final b = await phone('phone-b', {
        'memorise.method': 'ayahByAyah',
        'home.activity': '{"2026-12-02":["readQuran"]}',
      });
      await b.db
          .into(b.db.duaCards)
          .insert(
            DuaCardsCompanion.insert(name: 'Local', createdAt: DateTime(2026)),
          );
      await goal(b.db, 'quran', 3);
      await b.sync(server, 2000);

      // The account's goal wins over B's fresh default.
      final goals = {
        for (final g in await b.db.select(b.db.userGoals).get())
          g.kind: g.amount,
      };
      expect(goals['quran'], 10);
      expect(goals.containsKey('hadith'), isFalse);
      final cards = await b.db.select(b.db.duaCards).get();
      final morning = cards.singleWhere((c) => c.name == 'Morning');
      // Card ids differ per phone; the card goal follows the card.
      expect(goals['card:${morning.id}'], 1);
      final items = await b.db.select(b.db.duaCardItems).get();
      expect(items.single.card, morning.id);
      expect((await b.db.select(b.db.bookmarks).get()).single.ayahId, 255);
      expect((await b.db.select(b.db.readingLog).get()).single.seconds, 120);
      expect(b.prefs.getString('memorise.method'), 'pageInThree');
      // Days done on either phone are kept.
      expect(b.prefs.getString('home.activity'), contains('2026-12-01'));
      expect(b.prefs.getString('home.activity'), contains('2026-12-02'));

      // B's own card reaches A.
      await a.sync(server, 3000);
      expect(
        (await a.db.select(a.db.duaCards).get()).map((c) => c.name),
        containsAll(['Morning', 'Local']),
      );
      expect(a.prefs.getString('home.activity'), contains('2026-12-02'));
    },
  );

  test(
    'reading on two phones adds up; removing a bookmark removes it everywhere',
    () async {
      final server = FakeServer();
      final a = await phone('phone-a');
      final b = await phone('phone-b');
      await toggleAyahBookmark(a.db, 7);
      await read(a.db, '2026-12-03', 9, 60);
      await a.sync(server, 1000);
      await b.sync(server, 1100);
      await read(b.db, '2026-12-03', 10, 30);
      // B reads more of the same page A read.
      await (b.db.update(b.db.readingLog)..where((r) => r.page.equals(9)))
          .write(const ReadingLogCompanion(seconds: Value(100)));
      await toggleAyahBookmark(b.db, 7); // removes it
      await b.sync(server, 2000);
      await a.sync(server, 3000);

      int secs(List<ReadingLogData> rows, int page) =>
          rows.singleWhere((r) => r.page == page).seconds;
      final ra = await a.db.select(a.db.readingLog).get();
      final rb = await b.db.select(b.db.readingLog).get();
      expect(secs(ra, 9), 100);
      expect(secs(rb, 9), 100);
      expect(secs(ra, 10), 30);
      expect(await a.db.select(a.db.bookmarks).get(), isEmpty);

      // A reads page 9 again: both phones count it once more.
      await (a.db.update(a.db.readingLog)..where((r) => r.page.equals(9)))
          .write(const ReadingLogCompanion(seconds: Value(130)));
      await a.sync(server, 4000);
      await b.sync(server, 4100);
      expect(secs(await b.db.select(b.db.readingLog).get(), 9), 130);
      // Nothing more to send once both are in step.
      expect(await a.store.changes(5000), isEmpty);
      expect(await b.store.changes(5000), isEmpty);
    },
  );

  test('the newer change wins when both phones change a goal', () async {
    final server = FakeServer();
    final a = await phone('phone-a');
    final b = await phone('phone-b');
    await goal(a.db, 'quran', 5);
    await a.sync(server, 1000);
    await b.sync(server, 1100);
    await goal(a.db, 'quran', 6);
    await a.sync(server, 2000);
    await goal(b.db, 'quran', 8);
    await b.sync(server, 3000);
    await a.sync(server, 3100);
    final ga = await a.db.select(a.db.userGoals).getSingle();
    final gb = await b.db.select(b.db.userGoals).getSingle();
    expect((ga.amount, gb.amount), (8, 8));
  });

  test('activity days merge', () {
    expect(
      mergeActivity('{"d1":["a"]}', '{"d1":["b"],"d2":["a"]}'),
      '{"d1":["a","b"],"d2":["a"]}',
    );
  });

  group('ribbon', () {
    Future<Ribbon?> ribbonOf(UserDb db) async {
      final c = ProviderContainer(
        overrides: [userDbProvider.overrideWithValue(db)],
      );
      addTearDown(c.dispose);
      c.listen(ribbonProvider, (_, _) {});
      return c.read(ribbonProvider.future);
    }

    test('one ribbon: placing it again moves it; reading does not', () async {
      final a = await phone('phone-a');
      expect(await ribbonOf(a.db), isNull);
      await placeRibbon(a.db, page: 293);
      expect(await ribbonOf(a.db), (page: 293, ayahId: null));
      await saveLastRead(a.db, 1000);
      expect(await ribbonOf(a.db), (page: 293, ayahId: null));
      await placeRibbon(a.db, ayahId: 2150);
      expect(await ribbonOf(a.db), (page: null, ayahId: 2150));
      // Only last read and the ribbon: the page ribbon is gone.
      expect(await a.db.select(a.db.readingPositions).get(), hasLength(2));
      await removeRibbon(a.db);
      expect(await ribbonOf(a.db), isNull);
    });

    test(
      'the ribbon syncs, and moving it moves it on the other phone',
      () async {
        final server = FakeServer();
        final a = await phone('phone-a');
        final b = await phone('phone-b');
        await placeRibbon(a.db, page: 293);
        await a.sync(server, 1000);
        await b.sync(server, 2000);
        expect(await ribbonOf(b.db), (page: 293, ayahId: null));
        await placeRibbon(b.db, ayahId: 2150);
        await b.sync(server, 3000);
        await a.sync(server, 4000);
        expect(await ribbonOf(a.db), (page: null, ayahId: 2150));
        expect(
          (await a.db.select(a.db.readingPositions).get()).map((p) => p.view),
          [ribbonAyahView],
        );
      },
    );
  });
}
