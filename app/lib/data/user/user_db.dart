import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'user_db.g.dart';

/// A saved ayah or page.
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `ayah`, `page`, `hadith`, `dua` (a dua found in hadith) or `daily`
  /// (Hisn al-Muslim).
  TextColumn get kind => text()();
  IntColumn get ayahId => integer().nullable()();
  IntColumn get page => integer().nullable()();

  /// `hadith`: its hadith id; `dua`: its dua id; `daily`: its Hisn number.
  TextColumn get ref => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Where the person last read, one row per view (`ayah` or `page`).
class ReadingPositions extends Table {
  TextColumn get view => text()();
  IntColumn get ayahId => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {view};
}

/// A sentence the person highlighted in a tafsir, saved word for word.
class KeyPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tafsirId => text()();

  /// The tafsir passage it comes from.
  IntColumn get startAyahId => integer()();
  IntColumn get endAyahId => integer()();
  TextColumn get quote => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// The person's own reflection on an ayah. Private; never shown as tafsir.
class Reflections extends Table {
  IntColumn get ayahId => integer()();
  TextColumn get body => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {ayahId};
}

/// Time spent on each mushaf page, per day and hour: the goals' progress and
/// the wrap-ups are counted from it. The ayah-by-ayah reader logs the mushaf
/// page of the ayah on screen. [goal] is the goal it was read for (`quran`),
/// or empty for normal reading: only reading opened from a goal counts for it.
class ReadingLog extends Table {
  /// The local day, `yyyy-mm-dd`.
  TextColumn get day => text()();

  /// The local hour, 0–23 (for "when you read" in the wrap-ups).
  IntColumn get hour => integer()();
  IntColumn get page => integer()();
  TextColumn get goal => text().withDefault(const Constant(''))();
  IntColumn get seconds => integer()();

  @override
  Set<Column> get primaryKey => {day, hour, page, goal};
}

/// The person's own goals: one for the Quran and one for hadith.
@DataClassName('UserGoal')
class UserGoals extends Table {
  /// `quran`, `hadith` or `card:<id>`.
  TextColumn get kind => text()();

  /// `pages`, `khatm` or `minutes` for the Quran; `count` for hadith.
  TextColumn get measure => text()();

  /// Pages, days (khatm), minutes, or hadith.
  IntColumn get amount => integer()();

  /// `day` or `week` (pages and hadith; khatm and minutes are daily).
  TextColumn get per => text().withDefault(const Constant('day'))();

  /// Quran: the goal's own place in the mushaf, the page it opens on.
  IntColumn get position => integer().withDefault(const Constant(1))();

  /// The day (`yyyy-mm-dd`) it was set; a khatm counts pages from here.
  TextColumn get startDay => text()();

  /// Dua card routines: the days it is for, a bit per weekday (Monday = 1,
  /// Sunday = 64); 0 is every day.
  IntColumn get weekdays => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {kind};
}

/// Hadith counted for a goal on a day.
class GoalTicks extends Table {
  TextColumn get day => text()();
  TextColumn get goal => text()();
  IntColumn get count => integer()();

  @override
  Set<Column> get primaryKey => {day, goal};
}

/// A card of duas: what to recite, in order (Figma 24 and 26, without the
/// "when": that belongs to the goal the card is added to).
@DataClassName('DuaCard')
class DuaCards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// Who sent it, for a card added from someone's link or code.
  TextColumn get fromName => text().nullable()();
}

/// One item of a card: ayat from the Quran pack, or the person's own words.
@DataClassName('DuaCardItem')
class DuaCardItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get card => integer()();
  IntColumn get position => integer()();

  /// `quran`, `own`, `dua` (a dua found in hadith) or `daily` (Hisn al-Muslim).
  TextColumn get kind => text()();

  /// `dua`: its dua id in the hadith pack; `daily`: its Hisn number.
  TextColumn get ref => text().withDefault(const Constant(''))();

  /// Quran: the first and last ayah id of the range.
  IntColumn get ayahFrom => integer().nullable()();
  IntColumn get ayahTo => integer().nullable()();

  /// Own words: a title and the text, written by the person.
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();

  /// How many times it is recited each time.
  IntColumn get repeat => integer().withDefault(const Constant(1))();
}

/// When to remind the person of today's goals. [goal] empty: a general time,
/// for every goal not done yet; a goal key: that goal's own time instead.
@DataClassName('GoalReminder')
class GoalReminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get goal => text().withDefault(const Constant(''))();

  /// `prayer`: [offset] minutes after (negative: before) [prayer];
  /// `time`: at [minuteOfDay].
  TextColumn get mode => text()();
  TextColumn get prayer => text().nullable()();
  IntColumn get offset => integer().withDefault(const Constant(0))();
  IntColumn get minuteOfDay => integer().nullable()();
}

/// Sync: the content (a hash) each of this phone's documents had when last
/// synced, so what changed or was removed since is found by comparing.
class SyncMirror extends Table {
  TextColumn get tbl => text()();
  TextColumn get key => text()();
  TextColumn get hash => text()();

  @override
  Set<Column> get primaryKey => {tbl, key};
}

/// Sync: the lasting id of a row that only has a local number (cards, card
/// items, reminders), the same on every phone.
class SyncIds extends Table {
  TextColumn get tbl => text()();
  IntColumn get localId => integer()();
  TextColumn get uid => text()();

  @override
  Set<Column> get primaryKey => {tbl, localId};
}

/// Sync: what other phones added to a total (reading seconds, hadith
/// counted), already included in the local row; this phone's own share is
/// the row minus these.
class SyncRemote extends Table {
  TextColumn get tbl => text()();
  TextColumn get key => text()();
  TextColumn get device => text()();
  IntColumn get value => integer()();

  @override
  Set<Column> get primaryKey => {tbl, key, device};
}

/// The person's own data: bookmarks, reading position, key points,
/// reflections, the reading log and goals. Separate from the read-only packs.
@DriftDatabase(
  tables: [
    Bookmarks,
    ReadingPositions,
    KeyPoints,
    Reflections,
    ReadingLog,
    UserGoals,
    GoalTicks,
    DuaCards,
    DuaCardItems,
    GoalReminders,
    SyncMirror,
    SyncIds,
    SyncRemote,
  ],
)
class UserDb extends _$UserDb {
  UserDb(super.e);

  factory UserDb.open() => UserDb(driftDatabase(name: 'tadabr'));

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(readingLog);
        await m.createTable(userGoals);
        await m.createTable(goalTicks);
      }
      if (from < 3) {
        await m.createTable(duaCards);
        await m.createTable(duaCardItems);
        await m.createTable(goalReminders);
      }
      if (from >= 3 && from < 4) {
        await m.addColumn(userGoals, userGoals.weekdays);
        await m.addColumn(duaCardItems, duaCardItems.ref);
      }
      if (from < 5) await m.addColumn(bookmarks, bookmarks.ref);
      if (from < 6) {
        await m.createTable(syncMirror);
        await m.createTable(syncIds);
        await m.createTable(syncRemote);
      }
      if (from >= 3 && from < 7) await m.addColumn(duaCards, duaCards.fromName);
    },
  );
}
