import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'quran_pack_db.g.dart';

/// The downloaded Quran pack (`quran-v1.sqlite`), read-only. Its tables and
/// queries are declared in `quran_pack.drift`, mirroring the catalog schema.
@DriftDatabase(include: {'quran_pack.drift'})
class QuranPackDb extends _$QuranPackDb {
  QuranPackDb(super.e);

  factory QuranPackDb.open(File file) => QuranPackDb(
    NativeDatabase.createInBackground(
      file,
      setup: (db) => db.execute('PRAGMA query_only = ON'),
    ),
  );

  /// Matches the pack's `PRAGMA user_version` (= the catalog schema version),
  /// so drift never tries to create or migrate the read-only pack.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async => throw StateError('Quran pack has no schema version'),
    onUpgrade: (_, from, to) async =>
        throw StateError('Quran pack schema $from, app expects $to'),
  );

  /// Words of ayat [from]..[to] (mushaf words, signs attached), by ayah id
  /// and position; the ayah-end markers are left out.
  Future<Map<int, Map<int, String>>> wordsByAyah(int from, int to) async {
    final rows = await customSelect(
      "SELECT ayah_id, position, text FROM mushaf_word WHERE mushaf_id = 'qcf-v1' "
      "AND char_type = 'word' AND ayah_id BETWEEN ? AND ?",
      variables: [Variable.withInt(from), Variable.withInt(to)],
    ).get();
    final out = <int, Map<int, String>>{};
    for (final r in rows) {
      (out[r.read<int>('ayah_id')] ??= {})[r.read<int>('position')] = r
          .read<String>('text');
    }
    return out;
  }
}
