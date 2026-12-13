import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/hadith/hadith_providers.dart';
import '../../data/hadith/hadith_text.dart';
import '../../data/quran/quran_providers.dart';
import '../home/home_state.dart' show dayNumber;
import '../onboarding/onboarding_state.dart' show Prayer;
import '../quran/quran_text.dart';

/// The verse or hadith in a reminder: the words of the packs, with where
/// they are from. Only the references are listed here.
typedef ReminderText = ({String arabic, String english, String reference});

/// On reciting and following the Quran, for the routine.
const readingVerses = [
  (35, 29), (17, 9), (38, 29), (54, 17), (10, 57), (29, 45), //
];

/// On prayer, at every prayer.
const prayerVerses = [(2, 238), (29, 45), (20, 14), (2, 153), (11, 114)];

/// Hadith on prayer, by hadith id.
/// Riyad as-Salihin 429 (the river), Sahih Muslim 233b (expiation).
const prayerHadith = [1704240, 305730];

/// Hadith on one prayer. Bukhari 574: Fajr and Asr; Muslim 656a: Isha and
/// Fajr in congregation.
const hadithOfPrayer = {
  Prayer.fajr: [105731, 315240],
  Prayer.asr: [105731],
  Prayer.isha: [315240],
};

class ReminderTexts {
  const ReminderTexts({this.routine = const [], this.prayer = const {}});
  final List<ReminderText> routine;
  final Map<Prayer, List<ReminderText>> prayer;

  /// Another each day, and another for a later time the same day.
  ReminderText? forRoutine(DateTime at) => routine.isEmpty
      ? null
      : routine[(dayNumber(at) * 3 + at.hour ~/ 8) % routine.length];

  ReminderText? forPrayer(Prayer p, DateTime at) {
    final list = prayer[p] ?? const [];
    return list.isEmpty ? null : list[(dayNumber(at) + p.index) % list.length];
  }
}

const noReminderTexts = ReminderTexts();

/// Empty until the packs are on the phone; then kept for the app's life.
final reminderTextsProvider = FutureProvider<ReminderTexts>((ref) async {
  final quran = ref.watch(quranDbProvider);
  final hadith = ref.watch(hadithDbProvider);

  Future<List<ReminderText>> verses(List<(int, int)> list) async {
    if (quran == null) return const [];
    final names = {
      for (final s in await ref.watch(surahsProvider.future))
        s.surah: s.nameTranslit,
    };
    final out = <ReminderText>[];
    for (final (surah, ayah) in list) {
      final ayat = await quran.ayatOfSurah(defaultTranslation, surah).get();
      final a = ayat.where((x) => x.a.ayah == ayah).firstOrNull;
      final english = a?.translation?.trim() ?? '';
      if (a == null || english.isEmpty) continue;
      out.add((
        arabic: quranForDisplay(a.a.textUthmani),
        english: english,
        reference: '${names[surah] ?? ''} $surah:$ayah'.trim(),
      ));
    }
    return out;
  }

  final books = hadith == null
      ? const <String, String>{}
      : {
          for (final b in await ref.watch(hadithBooksProvider.future))
            b.bookId: b.nameEn,
        };
  Future<List<ReminderText>> sayings(List<int> ids) async {
    final out = <ReminderText>[];
    for (final id in ids) {
      final h = await hadith?.hadithById(id).getSingleOrNull();
      if (h == null) continue;
      out.add((
        arabic: h.arabic.trim(),
        english: h.english,
        reference: '${books[h.bookId] ?? ''} ${h.number}'.trim(),
      ));
    }
    return out;
  }

  final general = [
    ...await verses(prayerVerses),
    ...await sayings(prayerHadith),
  ];
  return ReminderTexts(
    routine: await verses(readingVerses),
    prayer: {
      for (final p in Prayer.values)
        p: [...await sayings(hadithOfPrayer[p] ?? const []), ...general],
    },
  );
});
