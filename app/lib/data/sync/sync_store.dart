import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../user/user_db.dart';

/// One document: a bookmark, a goal, a card, a reading-log share...
typedef SyncDoc = ({String t, String k, Map<String, Object?> d});

/// A document from the server: [d] is null when it was deleted.
typedef RemoteDoc = ({
  String t,
  String k,
  Map<String, Object?>? d,
  int u,
  String device,
});

/// A change to push: [d] null removes the document.
typedef SyncChange = ({String t, String k, Map<String, Object?>? d, int u});

/// The settings that belong to the person (synced). Theme, reader settings,
/// recent searches, hints and location stay on each phone.
const syncedPrefs = <String, bool>{
  // key → is a bool (else a string)
  'onboarding.answers.v1': false,
  'home.activity': false,
  'memorise.method': false,
  'goal.quran.begun': true,
  'goals.seeded': true,
  'reminders.seeded': true,
};

/// Turns the phone's own data into sync documents and applies documents from
/// other phones. The phone stays the main copy: what changed since the last
/// sync is found by comparing with [SyncMirror], so nothing else in the app
/// has to know about syncing.
///
/// Totals (reading seconds, hadith counted) are shared per phone: each phone
/// sends only its own share, and the local row is its own share plus the
/// other phones' ([SyncRemote]), so reading on two phones adds up.
class SyncStore {
  SyncStore(this.db, this.prefs, this.device);
  final UserDb db;
  final SharedPreferences prefs;

  /// This phone's id: its shares of the totals are filed under it.
  final String device;

  static String _id(String t, String k) => '$t\u0000$k';

  // --- Lasting ids for rows with only a local number -----------------------

  Future<String> _uidOf(String tbl, int localId) async {
    final found =
        await (db.select(db.syncIds)
              ..where((x) => x.tbl.equals(tbl) & x.localId.equals(localId)))
            .getSingleOrNull();
    if (found != null) return found.uid;
    final rnd = Random.secure();
    final uid = List.generate(
      16,
      (_) => rnd.nextInt(16).toRadixString(16),
    ).join();
    await db
        .into(db.syncIds)
        .insert(SyncIdsCompanion.insert(tbl: tbl, localId: localId, uid: uid));
    return uid;
  }

  Future<int?> _localOf(String tbl, String uid) async =>
      (await (db.select(db.syncIds)
                ..where((x) => x.tbl.equals(tbl) & x.uid.equals(uid)))
              .getSingleOrNull())
          ?.localId;

  /// The local card for [uid], made empty if it hasn't arrived yet (its
  /// document fills it in).
  Future<int> _cardFor(String uid) async {
    final known = await _localOf('card', uid);
    if (known != null) return known;
    final id = await db
        .into(db.duaCards)
        .insert(DuaCardsCompanion.insert(name: '', createdAt: DateTime.now()));
    await db
        .into(db.syncIds)
        .insert(SyncIdsCompanion.insert(tbl: 'card', localId: id, uid: uid));
    return id;
  }

  /// A goal key as synced: `card:<local id>` becomes `card:<lasting id>`.
  Future<String> _goalOut(String goal) async {
    if (!goal.startsWith('card:')) return goal;
    final id = int.tryParse(goal.substring(5));
    return id == null ? goal : 'card:${await _uidOf('card', id)}';
  }

  Future<String> _goalIn(String goal) async => goal.startsWith('card:')
      ? 'card:${await _cardFor(goal.substring(5))}'
      : goal;

  // --- Export ---------------------------------------------------------------

  Future<Map<String, int>> _remoteSums(String tbl) async {
    final sums = <String, int>{};
    for (final r in await (db.select(
      db.syncRemote,
    )..where((x) => x.tbl.equals(tbl))).get()) {
      sums[r.key] = (sums[r.key] ?? 0) + r.value;
    }
    return sums;
  }

  /// The tables, in the order documents are applied (cards before their
  /// items and the goals that name them).
  static const tables = [
    'pref',
    'card',
    'carditem',
    'goal',
    'reminder',
    'bookmark',
    'position',
    'keypoint',
    'reflection',
    'readlog',
    'tick',
  ];

  /// Every document this phone has now.
  Future<List<SyncDoc>> export() async => [
    for (final t in tables) ...await exportTable(t),
  ];

  /// This phone's documents of one table.
  Future<List<SyncDoc>> exportTable(String table) async {
    final out = <SyncDoc>[];
    void add(String t, String k, Map<String, Object?> d) =>
        out.add((t: t, k: k, d: d));
    switch (table) {
      case 'bookmark':
        for (final b in await db.select(db.bookmarks).get()) {
          add('bookmark', _bookmarkKey(b.kind, b.ayahId, b.page, b.ref), {
            'kind': b.kind,
            'ayahId': b.ayahId,
            'page': b.page,
            'ref': b.ref,
            'at': b.createdAt.millisecondsSinceEpoch,
          });
        }
      case 'position':
        for (final p in await db.select(db.readingPositions).get()) {
          add('position', p.view, {
            'ayahId': p.ayahId,
            'at': p.updatedAt.millisecondsSinceEpoch,
          });
        }
      case 'keypoint':
        for (final k in await db.select(db.keyPoints).get()) {
          add(
            'keypoint',
            _keyPointKey(k.tafsirId, k.startAyahId, k.endAyahId, k.quote),
            {
              'tafsirId': k.tafsirId,
              'start': k.startAyahId,
              'end': k.endAyahId,
              'quote': k.quote,
              'at': k.createdAt.millisecondsSinceEpoch,
            },
          );
        }
      case 'reflection':
        for (final r in await db.select(db.reflections).get()) {
          add('reflection', '${r.ayahId}', {
            'body': r.body,
            'at': r.updatedAt.millisecondsSinceEpoch,
          });
        }
      case 'readlog':
        final readRemote = await _remoteSums('readlog');
        for (final r in await db.select(db.readingLog).get()) {
          final base = '${r.day}|${r.hour}|${r.page}|${r.goal}';
          final own = r.seconds - (readRemote[base] ?? 0);
          if (own > 0) add('readlog', '$device|$base', {'s': own});
        }
      case 'tick':
        final tickRemote = await _remoteSums('tick');
        for (final x in await db.select(db.goalTicks).get()) {
          final base = '${x.day}|${await _goalOut(x.goal)}';
          final own = x.count - (tickRemote[base] ?? 0);
          if (own > 0) add('tick', '$device|$base', {'n': own});
        }
      case 'goal':
        for (final g in await db.select(db.userGoals).get()) {
          add('goal', await _goalOut(g.kind), {
            'measure': g.measure,
            'amount': g.amount,
            'per': g.per,
            'position': g.position,
            'startDay': g.startDay,
            'weekdays': g.weekdays,
          });
        }
      case 'card':
        for (final c in await db.select(db.duaCards).get()) {
          add('card', await _uidOf('card', c.id), {
            'name': c.name,
            'at': c.createdAt.millisecondsSinceEpoch,
            'from': c.fromName,
          });
        }
      case 'carditem':
        for (final i in await db.select(db.duaCardItems).get()) {
          add('carditem', await _uidOf('carditem', i.id), {
            'card': await _uidOf('card', i.card),
            'position': i.position,
            'kind': i.kind,
            'ref': i.ref,
            'ayahFrom': i.ayahFrom,
            'ayahTo': i.ayahTo,
            'title': i.title,
            'body': i.body,
            'repeat': i.repeat,
          });
        }
      case 'reminder':
        for (final r in await db.select(db.goalReminders).get()) {
          add('reminder', await _uidOf('reminder', r.id), {
            'goal': await _goalOut(r.goal),
            'mode': r.mode,
            'prayer': r.prayer,
            'offset': r.offset,
            'minuteOfDay': r.minuteOfDay,
          });
        }
      case 'pref':
        for (final MapEntry(key: k, value: isBool) in syncedPrefs.entries) {
          if (isBool) {
            final v = prefs.getBool(k);
            if (v != null) add('pref', k, {'b': v});
          } else {
            final v = prefs.getString(k);
            if (v != null) add('pref', k, {'s': v});
          }
        }
    }
    return out;
  }

  /// What changed or was removed since the last sync, stamped [now].
  Future<List<SyncChange>> changes(int now) async {
    final mirror = {
      for (final m in await db.select(db.syncMirror).get())
        _id(m.tbl, m.key): m,
    };
    final out = <SyncChange>[];
    final seen = <String>{};
    for (final doc in await export()) {
      final id = _id(doc.t, doc.k);
      seen.add(id);
      if (mirror[id]?.hash != hashOf(doc.d)) {
        out.add((t: doc.t, k: doc.k, d: doc.d, u: now));
      }
    }
    for (final MapEntry(key: id, value: m) in mirror.entries) {
      if (!seen.contains(id)) out.add((t: m.tbl, k: m.key, d: null, u: now));
    }
    return out;
  }

  /// Records [pushed] as synced.
  Future<void> markPushed(List<SyncChange> pushed) => db.batch((b) {
    for (final c in pushed) {
      if (c.d == null) {
        b.deleteWhere(
          db.syncMirror,
          (m) => m.tbl.equals(c.t) & m.key.equals(c.k),
        );
      } else {
        b.insert(
          db.syncMirror,
          SyncMirrorCompanion.insert(tbl: c.t, key: c.k, hash: hashOf(c.d!)),
          mode: InsertMode.insertOrReplace,
        );
      }
    }
  });

  // --- Apply ----------------------------------------------------------------

  /// Applies another phone's document (or the account's, on the first sync).
  /// Returns true if a setting changed (the app re-reads settings then).
  ///
  /// A document this phone changed and hasn't sent yet is left alone unless
  /// [force]: the next sync sends this phone's version, the newer one.
  Future<bool> apply(RemoteDoc doc, {bool force = false}) async {
    final additive = doc.t == 'readlog' || doc.t == 'tick';
    if (additive) {
      await _applyShare(doc);
      return false;
    }
    final mirror =
        await (db.select(db.syncMirror)
              ..where((m) => m.tbl.equals(doc.t) & m.key.equals(doc.k)))
            .getSingleOrNull();
    final d = doc.d;
    if (d != null && mirror?.hash == hashOf(d)) return false; // already so
    if (!force && await _changedHere(doc.t, doc.k, mirror?.hash)) return false;

    final pref = await _applyDoc(doc.t, doc.k, d);
    // What the phone now holds for it, so it isn't sent back as a change.
    final now = await _localDoc(doc.t, doc.k);
    if (now == null) {
      await (db.delete(
        db.syncMirror,
      )..where((m) => m.tbl.equals(doc.t) & m.key.equals(doc.k))).go();
    } else if (d != null) {
      await db
          .into(db.syncMirror)
          .insert(
            SyncMirrorCompanion.insert(tbl: doc.t, key: doc.k, hash: hashOf(d)),
            mode: InsertMode.insertOrReplace,
          );
    }
    return pref;
  }

  Future<bool> _changedHere(String t, String k, String? mirrorHash) async {
    final local = await _localDoc(t, k);
    if (mirrorHash == null) return false; // new here: the account's wins
    return local == null || hashOf(local) != mirrorHash;
  }

  Future<Map<String, Object?>?> _localDoc(String t, String k) async {
    for (final doc in await exportTable(t)) {
      if (doc.t == t && doc.k == k) return doc.d;
    }
    return null;
  }

  Future<void> _applyShare(RemoteDoc doc) async {
    final bar = doc.k.indexOf('|');
    if (bar < 0) return;
    final from = doc.k.substring(0, bar);
    if (from == device) return; // this phone's own share
    final base = doc.k.substring(bar + 1);
    final value = doc.d == null
        ? 0
        : ((doc.d![doc.t == 'readlog' ? 's' : 'n'] as num?) ?? 0).toInt();
    final old =
        (await (db.select(db.syncRemote)..where(
                  (r) =>
                      r.tbl.equals(doc.t) &
                      r.key.equals(base) &
                      r.device.equals(from),
                ))
                .getSingleOrNull())
            ?.value ??
        0;
    final delta = value - old;
    await db
        .into(db.syncRemote)
        .insert(
          SyncRemoteCompanion.insert(
            tbl: doc.t,
            key: base,
            device: from,
            value: value,
          ),
          mode: InsertMode.insertOrReplace,
        );
    if (delta == 0) return;
    final parts = base.split('|');
    if (doc.t == 'readlog' && parts.length == 4) {
      final day = parts[0], goal = parts[3];
      final hour = int.parse(parts[1]), page = int.parse(parts[2]);
      final row =
          await (db.select(db.readingLog)..where(
                (r) =>
                    r.day.equals(day) &
                    r.hour.equals(hour) &
                    r.page.equals(page) &
                    r.goal.equals(goal),
              ))
              .getSingleOrNull();
      await db
          .into(db.readingLog)
          .insert(
            ReadingLogCompanion.insert(
              day: day,
              hour: hour,
              page: page,
              goal: Value(goal),
              seconds: max(0, (row?.seconds ?? 0) + delta),
            ),
            mode: InsertMode.insertOrReplace,
          );
    } else if (doc.t == 'tick' && parts.length == 2) {
      final day = parts[0], goal = await _goalIn(parts[1]);
      final row =
          await (db.select(db.goalTicks)
                ..where((r) => r.day.equals(day) & r.goal.equals(goal)))
              .getSingleOrNull();
      await db
          .into(db.goalTicks)
          .insert(
            GoalTicksCompanion.insert(
              day: day,
              goal: goal,
              count: max(0, (row?.count ?? 0) + delta),
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }

  /// Writes one document into the phone; true if it was a setting.
  Future<bool> _applyDoc(String t, String k, Map<String, Object?>? d) async {
    int? i(String f) => (d?[f] as num?)?.toInt();
    String s(String f) => (d?[f] as String?) ?? '';
    DateTime at() => DateTime.fromMillisecondsSinceEpoch(i('at') ?? 0);
    switch (t) {
      case 'bookmark':
        final p = k.split('|');
        if (p.length < 4) return false;
        final kind = p[0], ref = p.sublist(3).join('|');
        final ayahId = int.tryParse(p[1]), page = int.tryParse(p[2]);
        Expression<bool> same(Bookmarks b) =>
            b.kind.equals(kind) &
            b.ref.equals(ref) &
            (ayahId == null ? b.ayahId.isNull() : b.ayahId.equals(ayahId)) &
            (page == null ? b.page.isNull() : b.page.equals(page));
        await (db.delete(db.bookmarks)..where(same)).go();
        if (d != null) {
          await db
              .into(db.bookmarks)
              .insert(
                BookmarksCompanion.insert(
                  kind: kind,
                  ayahId: Value(ayahId),
                  page: Value(page),
                  ref: Value(ref),
                  createdAt: at(),
                ),
              );
        }
      case 'position':
        if (d == null) {
          await (db.delete(
            db.readingPositions,
          )..where((p) => p.view.equals(k))).go();
        } else {
          await db
              .into(db.readingPositions)
              .insert(
                ReadingPositionsCompanion.insert(
                  view: k,
                  ayahId: i('ayahId') ?? 1,
                  updatedAt: at(),
                ),
                mode: InsertMode.insertOrReplace,
              );
        }
      case 'keypoint':
        for (final row in await db.select(db.keyPoints).get()) {
          if (_keyPointKey(
                row.tafsirId,
                row.startAyahId,
                row.endAyahId,
                row.quote,
              ) ==
              k) {
            await (db.delete(
              db.keyPoints,
            )..where((x) => x.id.equals(row.id))).go();
          }
        }
        if (d != null) {
          await db
              .into(db.keyPoints)
              .insert(
                KeyPointsCompanion.insert(
                  tafsirId: s('tafsirId'),
                  startAyahId: i('start') ?? 0,
                  endAyahId: i('end') ?? 0,
                  quote: s('quote'),
                  createdAt: at(),
                ),
              );
        }
      case 'reflection':
        final ayahId = int.tryParse(k);
        if (ayahId == null) return false;
        if (d == null) {
          await (db.delete(
            db.reflections,
          )..where((r) => r.ayahId.equals(ayahId))).go();
        } else {
          await db
              .into(db.reflections)
              .insert(
                ReflectionsCompanion.insert(
                  ayahId: Value(ayahId),
                  body: s('body'),
                  updatedAt: at(),
                ),
                mode: InsertMode.insertOrReplace,
              );
        }
      case 'goal':
        final kind = await _goalIn(k);
        if (d == null) {
          await (db.delete(
            db.userGoals,
          )..where((g) => g.kind.equals(kind))).go();
        } else {
          await db
              .into(db.userGoals)
              .insert(
                UserGoalsCompanion.insert(
                  kind: kind,
                  measure: s('measure'),
                  amount: i('amount') ?? 1,
                  per: Value(d['per'] as String? ?? 'day'),
                  position: Value(i('position') ?? 1),
                  startDay: s('startDay'),
                  weekdays: Value(i('weekdays') ?? 0),
                ),
                mode: InsertMode.insertOrReplace,
              );
        }
      case 'card':
        if (d == null) {
          final id = await _localOf('card', k);
          if (id != null) {
            await (db.delete(db.duaCards)..where((c) => c.id.equals(id))).go();
            await _forget('card', id);
          }
        } else {
          final id = await _cardFor(k);
          await (db.update(db.duaCards)..where((c) => c.id.equals(id))).write(
            DuaCardsCompanion(
              name: Value(s('name')),
              createdAt: Value(at()),
              fromName: Value(d['from'] as String?),
            ),
          );
        }
      case 'carditem':
        final id = await _localOf('carditem', k);
        if (d == null) {
          if (id != null) {
            await (db.delete(
              db.duaCardItems,
            )..where((x) => x.id.equals(id))).go();
            await _forget('carditem', id);
          }
        } else {
          final row = DuaCardItemsCompanion.insert(
            card: await _cardFor(s('card')),
            position: i('position') ?? 0,
            kind: s('kind'),
            ref: Value(s('ref')),
            ayahFrom: Value(i('ayahFrom')),
            ayahTo: Value(i('ayahTo')),
            title: Value(s('title')),
            body: Value(s('body')),
            repeat: Value(i('repeat') ?? 1),
          );
          if (id == null) {
            final made = await db.into(db.duaCardItems).insert(row);
            await db
                .into(db.syncIds)
                .insert(
                  SyncIdsCompanion.insert(
                    tbl: 'carditem',
                    localId: made,
                    uid: k,
                  ),
                );
          } else {
            await (db.update(
              db.duaCardItems,
            )..where((x) => x.id.equals(id))).write(row);
          }
        }
      case 'reminder':
        final id = await _localOf('reminder', k);
        if (d == null) {
          if (id != null) {
            await (db.delete(
              db.goalReminders,
            )..where((x) => x.id.equals(id))).go();
            await _forget('reminder', id);
          }
        } else {
          final row = GoalRemindersCompanion.insert(
            goal: Value(await _goalIn(s('goal'))),
            mode: s('mode'),
            prayer: Value(d['prayer'] as String?),
            offset: Value(i('offset') ?? 0),
            minuteOfDay: Value(i('minuteOfDay')),
          );
          if (id == null) {
            final made = await db.into(db.goalReminders).insert(row);
            await db
                .into(db.syncIds)
                .insert(
                  SyncIdsCompanion.insert(
                    tbl: 'reminder',
                    localId: made,
                    uid: k,
                  ),
                );
          } else {
            await (db.update(
              db.goalReminders,
            )..where((x) => x.id.equals(id))).write(row);
          }
        }
      case 'pref':
        final isBool = syncedPrefs[k];
        if (isBool == null) return false;
        if (d == null) {
          await prefs.remove(k);
        } else if (isBool) {
          // Once true on any phone (begun, seeded), true everywhere.
          await prefs.setBool(
            k,
            (d['b'] == true) || (prefs.getBool(k) ?? false),
          );
        } else if (k == 'home.activity') {
          await prefs.setString(
            k,
            mergeActivity(prefs.getString(k), d['s'] as String?),
          );
        } else {
          await prefs.setString(k, s('s'));
        }
        return true;
    }
    return false;
  }

  Future<void> _forget(String tbl, int localId) => (db.delete(
    db.syncIds,
  )..where((x) => x.tbl.equals(tbl) & x.localId.equals(localId))).go();

  /// On joining an account that already has data: drops this phone's goals
  /// and reminder times the account doesn't have (they were only the
  /// defaults from this phone's onboarding; the account's are kept).
  Future<void> dropDefaults() async {
    final synced = {
      for (final m in await db.select(db.syncMirror).get()) _id(m.tbl, m.key),
    };
    for (final t in ['goal', 'reminder']) {
      for (final doc in await exportTable(t)) {
        if (synced.contains(_id(t, doc.k))) continue;
        await _applyDoc(t, doc.k, null);
      }
    }
  }

  /// After signing out: this phone starts over with the next account (its
  /// data then counts as its own).
  Future<void> reset() async {
    await db.delete(db.syncMirror).go();
    await db.delete(db.syncRemote).go();
  }
}

String _bookmarkKey(String kind, int? ayahId, int? page, String ref) =>
    '$kind|${ayahId ?? ''}|${page ?? ''}|$ref';

String _keyPointKey(String tafsir, int start, int end, String quote) =>
    '$tafsir|$start|$end|${sha1.convert(utf8.encode(quote)).toString().substring(0, 16)}';

/// A document's content as a short fingerprint (keys in order).
String hashOf(Map<String, Object?> d) =>
    sha1.convert(utf8.encode(_canonical(d))).toString();

String _canonical(Object? v) => switch (v) {
  final Map<String, Object?> m =>
    '{${(m.keys.toList()..sort()).map((k) => '${jsonEncode(k)}:${_canonical(m[k])}').join(',')}}',
  final List<Object?> l => '[${l.map(_canonical).join(',')}]',
  _ => jsonEncode(v),
};

/// Days with goals done, from two phones: every goal done on either.
String mergeActivity(String? a, String? b) {
  Map<String, Object?> read(String? s) {
    if (s == null) return const {};
    try {
      return (jsonDecode(s) as Map).cast<String, Object?>();
    } on Object {
      return const {};
    }
  }

  final out = <String, Set<String>>{};
  for (final m in [read(a), read(b)]) {
    for (final MapEntry(:key, :value) in m.entries) {
      if (value is List) {
        out.putIfAbsent(key, () => {}).addAll(value.whereType<String>());
      }
    }
  }
  final days = out.keys.toList()..sort();
  return jsonEncode({for (final d in days) d: out[d]!.toList()..sort()});
}
