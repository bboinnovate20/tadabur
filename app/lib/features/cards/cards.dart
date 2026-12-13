import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../goals/goals.dart';
import '../home/home_state.dart';

/// Dua cards: what to recite, in order. A card has no "when": it is added to a
/// goal, and the goal says when (the goal's reminder, or the general times).

/// The goal key of a card.
String cardGoalKey(int card) => 'card:$card';

/// The card of a goal key, or null for the Quran and hadith goals.
int? cardOfGoal(String kind) =>
    kind.startsWith('card:') ? int.tryParse(kind.substring(5)) : null;

/// An item being edited, before it is saved.
typedef CardItemDraft = ({
  String kind,
  String ref,
  int? ayahFrom,
  int? ayahTo,
  String title,
  String body,
  int repeat,
});

CardItemDraft draftOf(DuaCardItem i) => (
  kind: i.kind,
  ref: i.ref,
  ayahFrom: i.ayahFrom,
  ayahTo: i.ayahTo,
  title: i.title,
  body: i.body,
  repeat: i.repeat,
);

final cardsProvider = StreamProvider<List<DuaCard>>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(
    db.duaCards,
  )..orderBy([(c) => OrderingTerm(expression: c.createdAt)])).watch();
});

final cardProvider = StreamProvider.family<DuaCard?, int>((ref, id) {
  final db = ref.watch(userDbProvider);
  return (db.select(
    db.duaCards,
  )..where((c) => c.id.equals(id))).watchSingleOrNull();
});

final cardItemsProvider = StreamProvider.family<List<DuaCardItem>, int>((
  ref,
  card,
) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.duaCardItems)
        ..where((i) => i.card.equals(card))
        ..orderBy([(i) => OrderingTerm(expression: i.position)]))
      .watch();
});

/// Item counts of every card, for lists.
final cardItemCountsProvider = StreamProvider<Map<int, int>>((ref) {
  final db = ref.watch(userDbProvider);
  return db.select(db.duaCardItems).watch().map((items) {
    final n = <int, int>{};
    for (final i in items) {
      n[i.card] = (n[i.card] ?? 0) + 1;
    }
    return n;
  });
});

/// Saves a card and replaces its items. Returns its id. [fromName]: who
/// sent it, for a new card added from a link or code.
Future<int> saveCard(
  UserDb db, {
  int? id,
  required String name,
  required List<CardItemDraft> items,
  DateTime? now,
  String? fromName,
}) => db.transaction(() async {
  final card =
      id ??
      await db
          .into(db.duaCards)
          .insert(
            DuaCardsCompanion.insert(
              name: name,
              createdAt: now ?? DateTime.now(),
              fromName: Value(fromName),
            ),
          );
  if (id != null) {
    await (db.update(db.duaCards)..where((c) => c.id.equals(id))).write(
      DuaCardsCompanion(name: Value(name)),
    );
  }
  await (db.delete(db.duaCardItems)..where((i) => i.card.equals(card))).go();
  for (final (n, i) in items.indexed) {
    await db
        .into(db.duaCardItems)
        .insert(
          DuaCardItemsCompanion.insert(
            card: card,
            position: n,
            kind: i.kind,
            ref: Value(i.ref),
            ayahFrom: Value(i.ayahFrom),
            ayahTo: Value(i.ayahTo),
            title: Value(i.title),
            body: Value(i.body),
            repeat: Value(i.repeat),
          ),
        );
  }
  return card;
});

/// Adds an item at the end of each of [cards] (the "Add to dua card" sheet).
Future<void> addToCards(UserDb db, Iterable<int> cards, CardItemDraft item) =>
    db.transaction(() async {
      for (final card in cards) {
        final last =
            await (db.select(db.duaCardItems)
                  ..where((i) => i.card.equals(card))
                  ..orderBy([
                    (i) => OrderingTerm(
                      expression: i.position,
                      mode: OrderingMode.desc,
                    ),
                  ])
                  ..limit(1))
                .getSingleOrNull();
        await db
            .into(db.duaCardItems)
            .insert(
              DuaCardItemsCompanion.insert(
                card: card,
                position: (last?.position ?? -1) + 1,
                kind: item.kind,
                ref: Value(item.ref),
                ayahFrom: Value(item.ayahFrom),
                ayahTo: Value(item.ayahTo),
                title: Value(item.title),
                body: Value(item.body),
                repeat: Value(item.repeat),
              ),
            );
      }
    });

/// Deletes a card, its items, its goal and the goal's reminders.
Future<void> deleteCard(UserDb db, int card) => db.transaction(() async {
  final key = cardGoalKey(card);
  await (db.delete(db.duaCardItems)..where((i) => i.card.equals(card))).go();
  await (db.delete(db.duaCards)..where((c) => c.id.equals(card))).go();
  await removeGoal(db, key);
  await (db.delete(db.goalReminders)..where((r) => r.goal.equals(key))).go();
});

/// Adds a card's routine: every day, or on [weekdays] (see [weekdayBit]). It
/// is a daily goal either way; on the days it is not for, it is not shown.
Future<void> addCardGoal(
  UserDb db,
  int card,
  DateTime now, {
  int weekdays = 0,
}) async {
  await saveGoal(
    db,
    kind: cardGoalKey(card),
    measure: 'card',
    amount: 1,
    per: GoalPer.day,
    today: dayKey(dayOf(now)),
  );
  await setCardDays(db, card, weekdays);
}

/// Changes which days a card's routine is for (0: every day).
Future<void> setCardDays(UserDb db, int card, int weekdays) =>
    (db.update(db.userGoals)..where((g) => g.kind.equals(cardGoalKey(card))))
        .write(UserGoalsCompanion(weekdays: Value(weekdays)));

/// The bit of a weekday ([DateTime.monday] … [DateTime.sunday]).
int weekdayBit(int weekday) => 1 << (weekday - 1);

/// Whether a routine on [weekdays] is for [day].
bool routineIsOn(int weekdays, DateTime day) =>
    weekdays == 0 || weekdays & weekdayBit(day.weekday) != 0;

/// Marks a card goal done (or not) for [day].
Future<void> setCardDone(UserDb db, int card, DateTime day, bool done) async {
  final key = cardGoalKey(card);
  final d = dayKey(dayOf(day));
  if (done) {
    await db
        .into(db.goalTicks)
        .insertOnConflictUpdate(
          GoalTicksCompanion.insert(day: d, goal: key, count: 1),
        );
  } else {
    await (db.delete(
      db.goalTicks,
    )..where((t) => t.day.equals(d) & t.goal.equals(key))).go();
  }
}

/// Days (`yyyy-mm-dd`) with a card finished: they count for the streak.
final cardDaysProvider = StreamProvider<Set<String>>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.goalTicks)..where((t) => t.goal.like('card:%')))
      .watch()
      .map((ticks) => {for (final t in ticks) t.day});
});
