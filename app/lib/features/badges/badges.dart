import 'dart:async' show unawaited;
import 'dart:convert';
import 'dart:math' show max;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, Localizations;

import '../../data/quran/quran_providers.dart'
    show mushafPageCount, surahPageEndsProvider;
import '../../data/user/user_db.dart' show ReadingLogData;
import '../../data/user/user_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../athar/athar.dart' show atharProvider;
import '../cards/cards.dart' show cardsProvider;
import '../goals/goals.dart' show pageReadSeconds;
import '../home/home_state.dart'
    show activityProvider, clockProvider, dayKey, dayOf;
import '../onboarding/onboarding_state.dart';
import '../profile/stats.dart';
import '../share/share_cards.dart' show BadgeShareCard, showShareCard;

/// A badge's group on the Badges screen.
enum BadgeGroup { streak, milestone, quran, achievement, ramadan }

/// Every badge (CAPABILITY-MAP decision 8). Earned once, kept forever.
/// Artwork: Figma `Badge` component, exported to assets/badges.
enum BadgeId {
  streak7(BadgeGroup.streak, days: 7),
  streak30(BadgeGroup.streak, days: 30),
  streak100(BadgeGroup.streak, days: 100),
  streak365(BadgeGroup.streak, days: 365),
  habits10(BadgeGroup.milestone, count: 10),
  habits40(BadgeGroup.milestone, count: 40),
  habits100(BadgeGroup.milestone, count: 100),
  hadith10(BadgeGroup.milestone, count: 10),
  hadith40(BadgeGroup.milestone, count: 40),
  hadith100(BadgeGroup.milestone, count: 100),
  juz(BadgeGroup.quran),
  surah(BadgeGroup.quran),
  kahf(BadgeGroup.quran),
  khatm(BadgeGroup.quran),
  ahlQuran(BadgeGroup.quran),
  niyyah(BadgeGroup.achievement),
  wafa(BadgeGroup.achievement),
  tadabbur(BadgeGroup.achievement),
  card(BadgeGroup.achievement),
  welcomeBack(BadgeGroup.achievement),
  ramadanKhatm(BadgeGroup.ramadan),
  ramadanHadith(BadgeGroup.ramadan);

  const BadgeId(this.group, {this.days, this.count});
  final BadgeGroup group;

  /// Streak badges: the days in a row.
  final int? days;

  /// Milestones: habits completed or hadith read.
  final int? count;

  /// Habit milestones (as against hadith ones).
  bool get habits => this == habits10 || this == habits40 || this == habits100;

  String image({required bool earned}) =>
      'assets/badges/${name}_${earned ? 'earned' : 'locked'}.png';

  String title(AppLocalizations l) => switch (this) {
    BadgeId.streak7 ||
    BadgeId.streak30 ||
    BadgeId.streak100 ||
    BadgeId.streak365 => l.badgeDays(days!),
    BadgeId.habits10 ||
    BadgeId.habits40 ||
    BadgeId.habits100 => l.badgeHabits(count!),
    BadgeId.hadith40 => 'Arbaʿīn',
    BadgeId.hadith10 || BadgeId.hadith100 => l.badgeHadithCount(count!),
    BadgeId.juz => l.badgeJuz,
    BadgeId.kahf => l.badgeKahf,
    BadgeId.ahlQuran => 'Ahl al-Qurʾān',
    BadgeId.card => l.badgeCard,
    BadgeId.welcomeBack => l.badgeBack,
    BadgeId.niyyah => 'Niyyah',
    BadgeId.wafa => 'Wafāʾ',
    BadgeId.surah => l.badgeSurah,
    BadgeId.tadabbur => 'Tadabbur',
    BadgeId.khatm => 'Khatm',
    BadgeId.ramadanKhatm => l.badgeRamadanKhatm,
    BadgeId.ramadanHadith => l.badgeRamadanHadith,
  };

  /// How it is earned.
  String how(AppLocalizations l) => switch (this) {
    BadgeId.streak7 ||
    BadgeId.streak30 ||
    BadgeId.streak100 ||
    BadgeId.streak365 => l.badgeHowStreak(days!),
    BadgeId.habits10 ||
    BadgeId.habits40 ||
    BadgeId.habits100 => l.badgeHowHabits(count!),
    BadgeId.hadith10 ||
    BadgeId.hadith40 ||
    BadgeId.hadith100 => l.badgeHowHadith(count!),
    BadgeId.juz => l.badgeHowJuz,
    BadgeId.kahf => l.badgeHowKahf,
    BadgeId.ahlQuran => l.badgeHowAhlQuran,
    BadgeId.card => l.badgeHowCard,
    BadgeId.welcomeBack => l.badgeHowBack,
    BadgeId.niyyah => l.badgeHowNiyyah,
    BadgeId.wafa => l.badgeHowWafa,
    BadgeId.surah => l.badgeHowSurah,
    BadgeId.tadabbur => l.badgeHowTadabbur,
    BadgeId.khatm => l.badgeHowKhatm,
    BadgeId.ramadanKhatm => l.badgeHowRamadanKhatm,
    BadgeId.ramadanHadith => l.badgeHowRamadanHadith,
  };
}

/// Opens [b]'s share card (earned on [day], a day key), as the goal cards on
/// Progress do.
void shareBadge(BuildContext context, BadgeId b, String day) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final earned = l.badgeEarnedOn(
    DateFormat.yMMMd(locale).format(DateTime.parse(day)),
  );
  unawaited(
    showShareCard(
      context,
      card: (name) => BadgeShareCard(
        image: b.image(earned: true),
        title: b.title(l),
        how: b.how(l),
        earned: earned,
        name: name,
      ),
    ),
  );
}

/// Earned badges with the day each was earned, and which are still new
/// (not yet claimed or seen). Kept on the phone.
typedef BadgeState = ({Map<BadgeId, String> earned, Set<BadgeId> fresh});

class BadgesNotifier extends Notifier<BadgeState> {
  static const storageKey = 'badges.v1';

  @override
  BadgeState build() {
    final raw = ref.read(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return (earned: const {}, fresh: const {});
    final json = jsonDecode(raw) as Map<String, dynamic>;
    BadgeId? of(String n) => BadgeId.values.asNameMap()[n];
    return (
      earned: {
        for (final MapEntry(:key, :value)
            in (json['earned'] as Map<String, dynamic>).entries)
          ?of(key): value as String,
      },
      fresh: {for (final n in (json['fresh'] as List).cast<String>()) ?of(n)},
    );
  }

  void _save() => ref
      .read(sharedPreferencesProvider)
      .setString(
        storageKey,
        jsonEncode({
          'earned': {for (final e in state.earned.entries) e.key.name: e.value},
          'fresh': [for (final b in state.fresh) b.name],
        }),
      );

  /// Earns [b] today; false if it was already earned.
  bool earn(BadgeId b) {
    if (state.earned.containsKey(b)) return false;
    final today = dayKey(dayOf(ref.read(clockProvider)()));
    state = (earned: {...state.earned, b: today}, fresh: {...state.fresh, b});
    _save();
    return true;
  }

  /// Seen on the Badges screen, or claimed.
  void seen(BadgeId b) {
    if (!state.fresh.contains(b)) return;
    state = (earned: state.earned, fresh: {...state.fresh}..remove(b));
    _save();
  }
}

final badgesProvider = NotifierProvider<BadgesNotifier, BadgeState>(
  BadgesNotifier.new,
);

/// Whether any reflection has been written.
final hasReflectionProvider = StreamProvider<bool>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(
    db.reflections,
  )..limit(1)).watch().map((rows) => rows.isNotEmpty);
});

/// Habits completed in all: each routine ticked on Home, each day.
final habitsDoneProvider = Provider<int>(
  (ref) => ref
      .watch(activityProvider)
      .values
      .fold(0, (n, goals) => n + goals.length),
);

/// Whether Surat al-Kahf has been read through on one Friday.
final kahfOnFridayProvider = Provider<bool>((ref) {
  final ends = ref.watch(surahPageEndsProvider(18)).value;
  if (ends == null || ends.isEmpty) return false;
  final pages = ends.values.toSet();
  final first = pages.reduce((a, b) => a < b ? a : b);
  final kahf = {for (var p = first; p <= pages.reduce(max); p++) p};
  final seconds = <String, Map<int, int>>{};
  for (final r
      in ref.watch(readingLogAllProvider).value ?? const <ReadingLogData>[]) {
    if (!kahf.contains(r.page)) continue;
    if (DateTime.parse(r.day).weekday != DateTime.friday) continue;
    final day = seconds.putIfAbsent(r.day, () => {});
    day[r.page] = (day[r.page] ?? 0) + r.seconds;
  }
  return seconds.values.any(
    (day) => kahf.every((p) => (day[p] ?? 0) >= pageReadSeconds),
  );
});

/// Whether a habit was done again after 7 or more days with none.
final welcomeBackProvider = Provider<bool>((ref) {
  final days = [
    for (final d in ref.watch(activeDaysProvider)) DateTime.parse(d),
  ]..sort();
  for (var i = 1; i < days.length; i++) {
    if (days[i].difference(days[i - 1]).inDays > 7) return true;
  }
  return false;
});

/// The badges that the app's own records show are earned: the intention,
/// streak and count milestones, mushaf pages, Qurans finished, a first
/// reflection and dua card, a return. The rest are earned where they happen
/// (a habit completed, a surah read to its end). Earning here is quiet; the
/// celebration is on Home.
final earnableBadgesProvider = Provider<Set<BadgeId>>((ref) {
  final best = ref.watch(streaksProvider).best;
  final totals = ref.watch(totalsProvider);
  final habits = ref.watch(habitsDoneProvider);
  final khatms = ref.watch(atharProvider).where((e) => e.khatm).length;
  return {
    if (ref.watch(onboardingProvider.select((a) => a.completed)))
      BadgeId.niyyah,
    for (final b in BadgeId.values) ...[
      if (b.days case final d? when best >= d) b,
      if (b.count case final n? when (b.habits ? habits : totals.hadith) >= n)
        b,
    ],
    if (totals.mushafPages >= 20) BadgeId.juz,
    if (totals.mushafPages >= mushafPageCount || khatms > 0) BadgeId.khatm,
    if (khatms >= 5) BadgeId.ahlQuran,
    if (ref.watch(kahfOnFridayProvider)) BadgeId.kahf,
    if (ref.watch(hasReflectionProvider).value ?? false) BadgeId.tadabbur,
    if (ref.watch(cardsProvider).value?.isNotEmpty ?? false) BadgeId.card,
    if (ref.watch(welcomeBackProvider)) BadgeId.welcomeBack,
  };
});
