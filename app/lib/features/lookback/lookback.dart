import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../data/quran/quran_providers.dart';
import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../badges/badges.dart';
import '../goals/goals.dart';
import '../hadith/hadith_reading.dart';
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart'
    show Prayer, QuranGoalKind, sharedPreferencesProvider;
import '../profile/stats.dart';

/// Look-backs (SPEC-wrapped.md): what was read in the Hijri month, the Hijri
/// year and the Gregorian year that ended last. Counted on the phone from
/// the logs each time it opens; only what was done, never what wasn't.

enum LookbackKind { month, hijriYear, year }

/// A period that has ended ([from] to [to], both included), and when the one
/// running now ends ([next]: the day its look-back is ready).
class LookbackPeriod {
  const LookbackPeriod({
    required this.kind,
    required this.from,
    required this.to,
    required this.next,
    required this.year,
    this.month = 0,
  });

  final LookbackKind kind;
  final DateTime from, to, next;

  /// Hijri for [LookbackKind.month] and [LookbackKind.hijriYear].
  final int year;

  /// The Hijri month (1–12); 0 for a year.
  final int month;

  String get id => switch (kind) {
    LookbackKind.month => 'month:$year-$month',
    LookbackKind.hijriYear => 'hijri:$year',
    LookbackKind.year => 'year:$year',
  };

  bool has(String day) =>
      day.compareTo(dayKey(from)) >= 0 && day.compareTo(dayKey(to)) <= 0;
}

/// The last period of [kind] that ended before [now].
LookbackPeriod lastPeriod(LookbackKind kind, DateTime now) {
  final today = dayOf(now);
  DateTime dayBefore(DateTime d) => DateTime(d.year, d.month, d.day - 1);
  if (kind == LookbackKind.year) {
    return LookbackPeriod(
      kind: kind,
      from: DateTime(today.year - 1),
      to: DateTime(today.year - 1, 12, 31),
      next: DateTime(today.year + 1),
      year: today.year - 1,
    );
  }
  final h = HijriCalendar.fromDate(today);
  final cal = HijriCalendar();
  DateTime first(int year, int month) =>
      dayOf(cal.hijriToGregorian(year, month, 1));
  if (kind == LookbackKind.hijriYear) {
    return LookbackPeriod(
      kind: kind,
      from: first(h.hYear - 1, 1),
      to: dayBefore(first(h.hYear, 1)),
      next: first(h.hYear + 1, 1),
      year: h.hYear - 1,
    );
  }
  final (year, month) = h.hMonth == 1
      ? (h.hYear - 1, 12)
      : (h.hYear, h.hMonth - 1);
  return LookbackPeriod(
    kind: kind,
    from: first(year, month),
    to: dayBefore(first(h.hYear, h.hMonth)),
    next: h.hMonth == 12
        ? first(h.hYear + 1, 1)
        : first(h.hYear, h.hMonth + 1),
    year: year,
    month: month,
  );
}

enum LookbackStoryKind {
  title,
  minutes,
  pages,
  goalDays,
  goalWeeks,
  khatm,
  surahs,
  active,
  streak,
  prayer,
  saved,
  books,
  hadith,
  badges,
  months,
  soFar,
  summary,
}

/// One card: numbers and references only. The words come from the app's
/// strings and names from the packs.
class LookbackStory {
  const LookbackStory(this.kind, {this.value = 0, this.top = const []});
  final LookbackStoryKind kind;
  final int value;

  /// (what, how many): surah numbers, book ids, badge names, months…
  final List<(String, int)> top;
}

/// What the stories are counted from.
class LookbackData {
  const LookbackData({
    this.log = const [],
    this.ticks = const [],
    this.goal,
    this.activeDays = const {},
    this.surahOfPage = const [],
    this.savedSurahs = const [],
    this.badges = const {},
    this.prayerAt,
  });

  final List<ReadingLogData> log;
  final List<GoalTick> ticks;
  final UserGoal? goal;

  /// Day keys.
  final Set<String> activeDays;

  /// The surah at the top of each mushaf page, page 1 first.
  final List<int> surahOfPage;

  /// (day, surah) of each saved ayah.
  final List<(String, int)> savedSurahs;

  /// Badge → the day it was earned.
  final Map<String, String> badges;

  /// The prayer before that hour; null without a location.
  final Prayer? Function(String day, int hour)? prayerAt;
}

List<(String, int)> _ranked(Map<String, int> counts) {
  final out = [for (final e in counts.entries) (e.key, e.value)]
    // The most first; equal ones in a fixed order.
    ..sort((a, b) => b.$2 != a.$2 ? b.$2 - a.$2 : a.$1.compareTo(b.$1));
  return out;
}

/// The cards of [p], in order; empty when nothing was recorded in it. Each
/// is shown only past its threshold (SPEC-wrapped.md).
List<LookbackStory> buildLookback(LookbackPeriod p, LookbackData data) {
  final log = [
    for (final r in data.log)
      if (p.has(r.day)) r,
  ];
  final ticks = [
    for (final t in data.ticks)
      if (p.has(t.day)) t,
  ];
  final reads = [
    for (final t in ticks)
      if (bookOfRead(t.goal) != null) t,
  ];
  final active = {
    for (final d in data.activeDays)
      if (p.has(d)) d,
  };
  final totals = totalsOf(log, ticks);
  final hadith = reads.length > totals.hadith ? reads.length : totals.hadith;
  final stories = <LookbackStory>[];
  void add(LookbackStory s) => stories.add(s);

  if (totals.minutes >= 30) {
    add(LookbackStory(LookbackStoryKind.minutes, value: totals.minutes));
  }
  if (totals.pages >= 10) {
    add(LookbackStory(LookbackStoryKind.pages, value: totals.pages));
  }

  // The Quran goal as it is now, over the days since it was set.
  final g = data.goal;
  if (g != null) {
    final byDay = goalByDay(g, log, const []);
    final weekly = g.period == GoalPer.week;
    final sums = <String, int>{};
    for (final MapEntry(:key, :value) in byDay.entries) {
      if (key.compareTo(g.startDay) < 0) continue;
      final at = weekly
          ? dayKey(periodStart(GoalPer.week, DateTime.parse(key)))
          : key;
      sums[at] = (sums[at] ?? 0) + value;
    }
    final met = sums.values.where((n) => n >= g.target).length;
    if (met >= 1) {
      add(
        LookbackStory(
          weekly ? LookbackStoryKind.goalWeeks : LookbackStoryKind.goalDays,
          value: met,
        ),
      );
    }
    if (g.quranMeasure == QuranGoalKind.khatm) {
      // How far the khatm had come by the end of the period.
      final read = pagesRead(
        data.log.where(
          (r) =>
              r.goal == g.kind &&
              r.day.compareTo(g.startDay) >= 0 &&
              r.day.compareTo(dayKey(p.to)) <= 0,
        ),
      );
      if (read >= 10) add(LookbackStory(LookbackStoryKind.khatm, value: read));
    }
  }

  final surahs = <String, int>{};
  for (final r in log) {
    if (r.page < 1 || r.page > data.surahOfPage.length) continue;
    final s = '${data.surahOfPage[r.page - 1]}';
    surahs[s] = (surahs[s] ?? 0) + r.seconds;
  }
  surahs.removeWhere((_, seconds) => seconds < 60);
  if (surahs.length >= 3) {
    add(
      LookbackStory(
        LookbackStoryKind.surahs,
        top: [
          for (final (s, seconds) in _ranked(surahs).take(5)) (s, seconds ~/ 60),
        ],
      ),
    );
  }

  final books = <String, int>{};
  final hadithDays = <String, int>{};
  for (final t in reads) {
    final book = bookOfRead(t.goal)!;
    books[book] = (books[book] ?? 0) + 1;
    final id = t.goal.substring(t.goal.lastIndexOf(':') + 1);
    hadithDays[id] = (hadithDays[id] ?? 0) + 1;
  }
  final topBooks = _ranked(books);
  if (topBooks.isNotEmpty && topBooks.first.$2 >= 5) {
    add(
      LookbackStory(LookbackStoryKind.books, top: topBooks.take(5).toList()),
    );
  }
  final topHadith = _ranked(hadithDays);
  if (topHadith.isNotEmpty && topHadith.first.$2 >= 2) {
    add(LookbackStory(LookbackStoryKind.hadith, top: [topHadith.first]));
  }

  if (active.length >= 3) {
    add(LookbackStory(LookbackStoryKind.active, value: active.length));
  }
  final streak = bestStreakOf(active.map(DateTime.parse));
  if (streak >= 7) {
    add(LookbackStory(LookbackStoryKind.streak, value: streak));
  }

  final prayerAt = data.prayerAt;
  if (prayerAt != null && {for (final r in log) r.day}.length >= 5) {
    final after = <String, int>{};
    for (final r in log) {
      final at = prayerAt(r.day, r.hour);
      if (at != null) after[at.name] = (after[at.name] ?? 0) + r.seconds;
    }
    final top = _ranked(after);
    if (top.isNotEmpty) {
      add(LookbackStory(LookbackStoryKind.prayer, top: [top.first]));
    }
  }

  final saved = <String, int>{};
  for (final (day, surah) in data.savedSurahs) {
    if (p.has(day)) saved['$surah'] = (saved['$surah'] ?? 0) + 1;
  }
  if (saved.isNotEmpty) {
    add(LookbackStory(LookbackStoryKind.saved, top: [_ranked(saved).first]));
  }

  final earned = [
    for (final MapEntry(:key, :value) in data.badges.entries)
      if (p.has(value)) (key, 1),
  ];
  if (earned.isNotEmpty) {
    add(LookbackStory(LookbackStoryKind.badges, top: earned));
  }

  if (p.kind != LookbackKind.month) {
    final perMonth = List.filled(12, 0);
    for (final MapEntry(:key, :value) in readingByDay(log).entries) {
      final d = DateTime.parse(key);
      final m = p.kind == LookbackKind.year
          ? d.month
          : HijriCalendar.fromDate(d).hMonth;
      perMonth[m - 1] += value.pages;
    }
    if (perMonth.where((n) => n > 0).length >= 2) {
      add(
        LookbackStory(
          LookbackStoryKind.months,
          top: [for (final (i, n) in perMonth.indexed) ('${i + 1}', n)],
        ),
      );
    }
  }

  // A month also shows the Hijri year so far.
  LookbackStory? soFar;
  if (p.kind == LookbackKind.month && p.month > 1) {
    final year = LookbackPeriod(
      kind: LookbackKind.hijriYear,
      from: dayOf(HijriCalendar().hijriToGregorian(p.year, 1, 1)),
      to: p.to,
      next: p.next,
      year: p.year,
    );
    soFar = _totals(LookbackStoryKind.soFar, year, data);
  }

  if (stories.isEmpty && soFar == null) return const [];
  final summary = _summary(
    LookbackStoryKind.summary,
    pages: totals.pages,
    minutes: totals.minutes,
    hadith: hadith,
    days: active.length,
  );
  return [
    const LookbackStory(LookbackStoryKind.title),
    // A month is short: its first seven, in the order above.
    ...p.kind == LookbackKind.month ? stories.take(7) : stories,
    ?soFar,
    if (summary.top.length >= 2) summary,
  ];
}

LookbackStory? _totals(
  LookbackStoryKind kind,
  LookbackPeriod p,
  LookbackData data,
) {
  final ticks = data.ticks.where((t) => p.has(t.day)).toList();
  final totals = totalsOf(data.log.where((r) => p.has(r.day)), ticks);
  final reads = ticks.where((t) => bookOfRead(t.goal) != null).length;
  final s = _summary(
    kind,
    pages: totals.pages,
    minutes: totals.minutes,
    hadith: reads > totals.hadith ? reads : totals.hadith,
    days: data.activeDays.where(p.has).length,
  );
  return s.top.isEmpty ? null : s;
}

/// The totals that are not zero.
LookbackStory _summary(
  LookbackStoryKind kind, {
  required int pages,
  required int minutes,
  required int hadith,
  required int days,
}) => LookbackStory(
  kind,
  top: [
    for (final (what, n) in [
      ('pages', pages),
      ('minutes', minutes),
      ('hadith', hadith),
      ('days', days),
    ])
      if (n > 0) (what, n),
  ],
);

/// The saved ayat with the day each was saved.
final _savedAyatProvider = StreamProvider<List<(String, int)>>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(db.bookmarks)..where((b) => b.ayahId.isNotNull()))
      .watch()
      .map((rows) => [for (final b in rows) (dayKey(b.createdAt), b.ayahId!)]);
});

/// Everything the look-backs count; null while it loads.
final lookbackDataProvider = Provider<LookbackData?>((ref) {
  final log = ref.watch(readingLogAllProvider).value;
  final ticks = ref.watch(goalTicksAllProvider).value;
  if (log == null || ticks == null) return null;
  final quran = ref.watch(quranDbProvider) != null;
  final pages = quran
      ? ref.watch(pageStartsProvider).value ?? const <AyahData>[]
      : const <AyahData>[];
  final surahs = quran
      ? ref.watch(surahsProvider).value ?? const <SurahData>[]
      : const <SurahData>[];
  int surahOf(int ayahId) {
    var left = ayahId;
    for (final s in surahs) {
      if (left <= s.ayahCount) return s.surah;
      left -= s.ayahCount;
    }
    return 0;
  }

  final where = ref.watch(prayerLocationProvider);
  final days = <String, PrayerDay>{};
  return LookbackData(
    log: log,
    ticks: ticks,
    goal: ref.watch(goalsProvider).value?[quranGoalKey],
    activeDays: ref.watch(activeDaysProvider),
    surahOfPage: [for (final a in pages) a.surah],
    savedSurahs: [
      if (surahs.isNotEmpty)
        for (final (day, id)
            in ref.watch(_savedAyatProvider).value ?? const <(String, int)>[])
          (day, surahOf(id)),
    ],
    badges: {
      for (final e in ref.watch(badgesProvider).earned.entries)
        e.key.name: e.value,
    },
    prayerAt: where == null
        ? null
        : (day, hour) {
            final d = DateTime.parse(day);
            final times = (days[day] ??= PrayerDay.at(where, d)).times;
            // The middle of that hour; before Fajr it is still the night.
            final at = DateTime(d.year, d.month, d.day, hour, 30);
            Prayer last = Prayer.isha;
            for (final p in Prayer.values) {
              if (!times[p]!.isAfter(at)) last = p;
            }
            return last;
          },
  );
});

typedef Lookback = ({LookbackPeriod period, List<LookbackStory> stories});

/// The look-back of each kind; its stories are empty when nothing was
/// recorded in the period (then only [LookbackPeriod.next] is shown).
final lookbacksProvider = Provider<List<Lookback>>((ref) {
  final data = ref.watch(lookbackDataProvider);
  final now = ref.watch(clockProvider)();
  return [
    for (final kind in LookbackKind.values)
      if (lastPeriod(kind, now) case final p)
        (
          period: p,
          stories: data == null ? const [] : buildLookback(p, data),
        ),
  ];
});

/// The look-backs already opened, by [LookbackPeriod.id].
class LookbacksSeen extends Notifier<Set<String>> {
  static const storageKey = 'lookback.seen';

  @override
  Set<String> build() => {
    ...?ref.read(sharedPreferencesProvider).getStringList(storageKey),
  };

  void see(String id) {
    if (state.contains(id)) return;
    state = {...state, id};
    ref
        .read(sharedPreferencesProvider)
        .setStringList(storageKey, state.toList());
  }
}

final lookbacksSeenProvider = NotifierProvider<LookbacksSeen, Set<String>>(
  LookbacksSeen.new,
);
