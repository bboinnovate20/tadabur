import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'user_db.dart';

export 'user_db.dart'
    show
        Bookmark,
        DuaCard,
        DuaCardItem,
        GoalReminder,
        GoalTick,
        KeyPoint,
        Reflection,
        UserDb,
        UserGoal;

/// The person's database. Overridden in tests with an in-memory one.
final userDbProvider = Provider<UserDb>((ref) {
  final db = UserDb.open();
  ref.onDispose(db.close);
  return db;
});

/// Where the person last read in the ayah-by-ayah reader.
final lastReadProvider = StreamProvider<int?>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.readingPositions)..where((p) => p.view.equals('ayah')))
      .watchSingleOrNull()
      .map((p) => p?.ayahId);
});

Future<void> saveLastRead(UserDb db, int ayahId) => db
    .into(db.readingPositions)
    .insertOnConflictUpdate(
      ReadingPositionsCompanion.insert(
        view: 'ayah',
        ayahId: ayahId,
        updatedAt: DateTime.now(),
      ),
    );

/// The ribbon: one place to come back to, like the ribbon in a printed
/// mushaf. Only the person moves it (reading elsewhere never does). Either a
/// mushaf page or an ayah, never both.
typedef Ribbon = ({int? page, int? ayahId});

/// Kept in ReadingPositions (synced as `position` documents). For a page the
/// row's ayahId column holds the page number.
const ribbonPageView = 'ribbon.page', ribbonAyahView = 'ribbon.ayah';

final ribbonProvider = StreamProvider<Ribbon?>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.readingPositions)
        ..where((p) => p.view.isIn([ribbonPageView, ribbonAyahView]))
        ..orderBy([(p) => OrderingTerm.desc(p.updatedAt)])
        ..limit(1))
      .watchSingleOrNull()
      .map(
        (p) => p == null
            ? null
            : p.view == ribbonPageView
            ? (page: p.ayahId, ayahId: null)
            : (page: null, ayahId: p.ayahId),
      );
});

/// Moves the ribbon to [page] or [ayahId] (one of them).
Future<void> placeRibbon(UserDb db, {int? page, int? ayahId}) {
  assert((page == null) != (ayahId == null));
  return db.transaction(() async {
    await removeRibbon(db);
    await db
        .into(db.readingPositions)
        .insert(
          ReadingPositionsCompanion.insert(
            view: page != null ? ribbonPageView : ribbonAyahView,
            ayahId: page ?? ayahId!,
            updatedAt: DateTime.now(),
          ),
        );
  });
}

Future<void> removeRibbon(UserDb db) => (db.delete(
  db.readingPositions,
)..where((p) => p.view.isIn([ribbonPageView, ribbonAyahView]))).go();

final bookmarksProvider = StreamProvider<List<Bookmark>>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.bookmarks)..orderBy([
        (b) => OrderingTerm.desc(b.createdAt),
        (b) => OrderingTerm.desc(b.id),
      ]))
      .watch();
});

/// Saves or removes an ayah bookmark; returns true if it is now saved.
Future<bool> toggleAyahBookmark(UserDb db, int ayahId) async {
  final existing = await (db.select(
    db.bookmarks,
  )..where((b) => b.kind.equals('ayah') & b.ayahId.equals(ayahId))).get();
  if (existing.isNotEmpty) {
    await (db.delete(
      db.bookmarks,
    )..where((b) => b.kind.equals('ayah') & b.ayahId.equals(ayahId))).go();
    return false;
  }
  await db
      .into(db.bookmarks)
      .insert(
        BookmarksCompanion.insert(
          kind: 'ayah',
          ayahId: Value(ayahId),
          createdAt: DateTime.now(),
        ),
      );
  return true;
}

/// Whether a hadith or dua is saved ([kind] `hadith`, `dua` or `daily`).
final itemBookmarkedProvider = StreamProvider.family<bool, (String, String)>((
  ref,
  item,
) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.bookmarks)
        ..where((b) => b.kind.equals(item.$1) & b.ref.equals(item.$2)))
      .watch()
      .map((rows) => rows.isNotEmpty);
});

/// Saves or removes a hadith or dua bookmark; returns true if it is now saved.
Future<bool> toggleItemBookmark(UserDb db, String kind, String ref) async {
  final mine = db.bookmarks.kind.equals(kind) & db.bookmarks.ref.equals(ref);
  final existing = await (db.select(db.bookmarks)..where((_) => mine)).get();
  if (existing.isNotEmpty) {
    await (db.delete(db.bookmarks)..where((_) => mine)).go();
    return false;
  }
  await db
      .into(db.bookmarks)
      .insert(
        BookmarksCompanion.insert(
          kind: kind,
          ref: Value(ref),
          createdAt: DateTime.now(),
        ),
      );
  return true;
}

Future<void> deleteBookmark(UserDb db, int id) =>
    (db.delete(db.bookmarks)..where((b) => b.id.equals(id))).go();

/// Key points saved from one tafsir passage, oldest first.
final keyPointsProvider = StreamProvider.family<List<KeyPoint>, (String, int)>((
  ref,
  passage,
) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.keyPoints)
        ..where(
          (k) =>
              k.tafsirId.equals(passage.$1) & k.startAyahId.equals(passage.$2),
        )
        ..orderBy([(k) => OrderingTerm.asc(k.id)]))
      .watch();
});

Future<void> addKeyPoint(
  UserDb db, {
  required String tafsirId,
  required int startAyahId,
  required int endAyahId,
  required String quote,
}) => db
    .into(db.keyPoints)
    .insert(
      KeyPointsCompanion.insert(
        tafsirId: tafsirId,
        startAyahId: startAyahId,
        endAyahId: endAyahId,
        quote: quote,
        createdAt: DateTime.now(),
      ),
    );

Future<void> deleteKeyPoint(UserDb db, int id) =>
    (db.delete(db.keyPoints)..where((k) => k.id.equals(id))).go();

final reflectionProvider = StreamProvider.family<Reflection?, int>((ref, ayah) {
  final db = ref.watch(userDbProvider);
  return (db.select(
    db.reflections,
  )..where((r) => r.ayahId.equals(ayah))).watchSingleOrNull();
});

/// Saves the reflection; an empty one is removed.
Future<void> saveReflection(UserDb db, int ayahId, String body) {
  if (body.trim().isEmpty) {
    return (db.delete(
      db.reflections,
    )..where((r) => r.ayahId.equals(ayahId))).go();
  }
  return db
      .into(db.reflections)
      .insertOnConflictUpdate(
        ReflectionsCompanion.insert(
          ayahId: Value(ayahId),
          body: body,
          updatedAt: DateTime.now(),
        ),
      );
}

/// Whether page [page] of the mushaf page view is saved.
final pageBookmarkedProvider = StreamProvider.family<bool, int>((ref, page) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.bookmarks)
        ..where((b) => b.kind.equals('page') & b.page.equals(page)))
      .watch()
      .map((rows) => rows.isNotEmpty);
});

/// Saves or removes a page bookmark; returns true if it is now saved.
Future<bool> togglePageBookmark(UserDb db, int page) async {
  final where = db.delete(db.bookmarks)
    ..where((b) => b.kind.equals('page') & b.page.equals(page));
  if (await where.go() > 0) return false;
  await db
      .into(db.bookmarks)
      .insert(
        BookmarksCompanion.insert(
          kind: 'page',
          page: Value(page),
          createdAt: DateTime.now(),
        ),
      );
  return true;
}
