import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'hadith_pack_db.g.dart';

/// The downloaded hadith pack (`hadith-sunnah-v1.sqlite`), read-only.
@DriftDatabase(include: {'hadith_pack.drift'})
class HadithPackDb extends _$HadithPackDb {
  HadithPackDb(super.e);

  factory HadithPackDb.open(File file) => HadithPackDb(
    NativeDatabase.createInBackground(
      file,
      setup: (db) => db.execute('PRAGMA query_only = ON'),
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async =>
        throw StateError('hadith pack has no schema version'),
    onUpgrade: (_, from, to) async =>
        throw StateError('hadith pack schema $from, app expects $to'),
  );
}
