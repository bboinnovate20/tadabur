import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'extra_pack_db.g.dart';

/// A downloaded translation or reciter pack (catalog: translation_schema.sql,
/// reciter_schema.sql), read-only. Read with plain SQL: each kind has its own
/// tables.
@DriftDatabase()
class ExtraPackDb extends _$ExtraPackDb {
  ExtraPackDb(super.e);

  factory ExtraPackDb.open(File file) => ExtraPackDb(
    NativeDatabase.createInBackground(
      file,
      setup: (db) => db.execute('PRAGMA query_only = ON'),
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async => throw StateError('pack has no schema version'),
    onUpgrade: (_, from, to) async =>
        throw StateError('pack schema $from, app expects $to'),
  );

  /// Plain text of a translation for ayat [from]..[to].
  Future<Map<int, String>> translation(String id, int from, int to) async {
    final rows = await customSelect(
      'SELECT ayah_id, text_plain FROM translation '
      'WHERE translation_id = ? AND ayah_id BETWEEN ? AND ?',
      variables: [
        Variable.withString(id),
        Variable.withInt(from),
        Variable.withInt(to),
      ],
    ).get();
    return {
      for (final r in rows)
        r.read<int>('ayah_id'): r.read<String>('text_plain'),
    };
  }

  /// A reciter's audio for ayat [from]..[to], in order.
  Future<List<({int ayahId, String url, int durationMs})>> recitation(
    String id,
    int from,
    int to,
  ) async {
    final rows = await customSelect(
      'SELECT ayah_id, url, duration_ms FROM recitation '
      'WHERE reciter_id = ? AND ayah_id BETWEEN ? AND ? ORDER BY ayah_id',
      variables: [
        Variable.withString(id),
        Variable.withInt(from),
        Variable.withInt(to),
      ],
    ).get();
    return [
      for (final r in rows)
        (
          ayahId: r.read<int>('ayah_id'),
          url: r.read<String>('url'),
          durationMs: r.read<int>('duration_ms'),
        ),
    ];
  }

  /// A reciter's word timings for ayat [from]..[to].
  Future<Map<int, Map<int, (int, int)>>> timings(String id, int from, int to) =>
      wordTimings(this, id, from, to);
}

/// Word timings (ayah id → word position → (start, end) ms) from a pack's
/// `recitation_segment` table; a word recited in parts spans them all.
Future<Map<int, Map<int, (int, int)>>> wordTimings(
  GeneratedDatabase db,
  String reciter,
  int from,
  int to,
) async {
  final rows = await db
      .customSelect(
        'SELECT ayah_id, word_position AS p, MIN(start_ms) AS s, MAX(end_ms) AS e '
        'FROM recitation_segment WHERE reciter_id = ? AND ayah_id BETWEEN ? AND ? '
        'GROUP BY ayah_id, word_position',
        variables: [
          Variable.withString(reciter),
          Variable.withInt(from),
          Variable.withInt(to),
        ],
      )
      .get();
  final out = <int, Map<int, (int, int)>>{};
  for (final r in rows) {
    (out[r.read<int>('ayah_id')] ??= {})[r.read<int>('p')] = (
      r.read<int>('s'),
      r.read<int>('e'),
    );
  }
  return out;
}
