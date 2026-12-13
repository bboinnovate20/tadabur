import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One ayah with its translation, from `assets/fixtures/onboarding_quran.json`
/// (generated from the catalog by `tool/gen_onboarding_quran.py`; never hand-typed).
class FixtureAyah {
  const FixtureAyah({
    required this.surah,
    required this.ayah,
    required this.text,
    required this.translation,
  });
  final int surah, ayah;
  final String text, translation;
}

class OnboardingQuran {
  const OnboardingQuran({
    required this.welcomeSurahName,
    required this.welcomeRef,
    required this.welcomeExcerpt,
    required this.welcomeTranslation,
    required this.taskSurahName,
    required this.taskAyat,
    required this.translationName,
  });

  final String welcomeSurahName, welcomeRef, welcomeExcerpt, welcomeTranslation;
  final String taskSurahName, translationName;
  final List<FixtureAyah> taskAyat;

  /// e.g. "94:5–6".
  String get taskRef =>
      '${taskAyat.first.surah}:${taskAyat.first.ayah}–${taskAyat.last.ayah}';

  factory OnboardingQuran.fromJson(Map<String, dynamic> j) {
    final w = j['welcome'] as Map<String, dynamic>;
    final t = j['firstTask'] as Map<String, dynamic>;
    return OnboardingQuran(
      welcomeSurahName: w['surahName'] as String,
      welcomeRef: '${w['surah']}:${w['ayah']}',
      welcomeExcerpt: w['excerpt'] as String,
      welcomeTranslation: w['translationExcerpt'] as String,
      taskSurahName: t['surahName'] as String,
      translationName: t['translationName'] as String,
      taskAyat: [
        for (final a in (t['ayat'] as List).cast<Map<String, dynamic>>())
          FixtureAyah(
            surah: a['surah'] as int,
            ayah: a['ayah'] as int,
            text: a['text'] as String,
            translation: a['translation'] as String,
          ),
      ],
    );
  }
}

final onboardingQuranProvider = FutureProvider<OnboardingQuran>((ref) async {
  final raw = await rootBundle.loadString(
    'assets/fixtures/onboarding_quran.json',
  );
  return OnboardingQuran.fromJson(jsonDecode(raw) as Map<String, dynamic>);
});
