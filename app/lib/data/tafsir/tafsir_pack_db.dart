import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'tafsir_pack_db.g.dart';

/// A downloaded tafsir pack (e.g. `tafsir-ibn-kathir-en.sqlite`), read-only.
@DriftDatabase(include: {'tafsir_pack.drift'})
class TafsirPackDb extends _$TafsirPackDb {
  TafsirPackDb(super.e);

  factory TafsirPackDb.open(File file) => TafsirPackDb(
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
        throw StateError('tafsir pack has no schema version'),
    onUpgrade: (_, from, to) async =>
        throw StateError('tafsir pack schema $from, app expects $to'),
  );
}
