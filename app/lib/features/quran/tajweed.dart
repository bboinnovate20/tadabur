import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/quran/quran_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'reading_settings.dart' show ReaderTheme;

/// The tajweed colour key, as Quran.com shows it (approved 25 Nov 2026): one
/// key for every font and the mushaf page, in Quran.com's colours for each
/// reader theme (quran.com-frontend-next, TajweedBar.module.scss).
///
/// DigitalKhatt decides which letters carry a rule with its own engine;
/// Scheherazade New and Uthmanic Hafs take Quran Foundation's rules.
/// Either way each rule is painted in the colour below.
enum TajweedRule {
  silent(
    light: Color(0xFFA5A5A5),
    sepia: Color(0xFFABABAB),
    dark: Color(0xFF999999),
    engine: 0x9C9A9B,
    arabic: 'لا تُلفظ',
  ),
  madd2(
    light: Color(0xFFCE9E00),
    sepia: Color(0xFFC09725),
    dark: Color(0xFFFFC1E0),
    engine: 0xC38A08,
    arabic: 'مد طبيعي',
  ),
  madd246(
    light: Color(0xFFFF7B00),
    sepia: Color(0xFFE67B00),
    dark: Color(0xFFFF8E3B),
    engine: 0xF47216,
    arabic: 'مد جائز',
  ),
  madd45(
    light: Color(0xFFF40000),
    sepia: Color(0xFFFF0000),
    dark: Color(0xFFFF5E8E),
    engine: 0xEC008C,
    arabic: 'مد واجب',
  ),
  madd6(
    light: Color(0xFFB50000),
    sepia: Color(0xFFB7001C),
    dark: Color(0xFFE30000),
    engine: 0x8C0000,
    arabic: 'مد لازم',
  ),
  ghunnah(
    light: Color(0xFF09B000),
    sepia: Color(0xFF09B000),
    dark: Color(0xFF26B55D),
    engine: 0x00A650,
    arabic: 'غنة · إخفاء',
  ),
  qalqalah(
    light: Color(0xFF2FADFF),
    sepia: Color(0xFF00B4E0),
    dark: Color(0xFF00DEFF),
    engine: 0x00ADEF,
    arabic: 'قلقلة',
  ),
  tafkhim(
    light: Color(0xFF3F48E6),
    sepia: Color(0xFF134FE1),
    dark: Color(0xFF3C84D5),
    engine: 0x006694,
    arabic: 'تفخيم',
  );

  const TajweedRule({
    required this.light,
    required this.sepia,
    required this.dark,
    required this.engine,
    required this.arabic,
  });
  final Color light, sepia, dark;

  /// The colour DigitalKhatt's engine gives this rule (0xRRGGBB).
  final int engine;
  final String arabic;

  Color colour(ReaderTheme theme) => switch (theme) {
    ReaderTheme.light => light,
    ReaderTheme.sepia => sepia,
    ReaderTheme.dark => dark,
  };

  String title(AppLocalizations l) => switch (this) {
    silent => l.tajweedSilent,
    madd2 => l.tajweedMadd2,
    madd246 => l.tajweedMadd246,
    madd45 => l.tajweedMadd45,
    madd6 => l.tajweedMadd6,
    ghunnah => l.tajweedGhunnah,
    qalqalah => l.tajweedQalqalah,
    tafkhim => l.tajweedTafkhim,
  };

  String subtitle(AppLocalizations l) => switch (this) {
    silent => l.tajweedSilentSub,
    madd2 => l.tajweedMadd2Sub,
    madd246 => l.tajweedMadd246Sub,
    madd45 => l.tajweedMadd45Sub,
    madd6 => l.tajweedMadd6Sub,
    ghunnah => l.tajweedGhunnahSub,
    qalqalah => l.tajweedQalqalahSub,
    tafkhim => l.tajweedTafkhimSub,
  };

  /// The rule DigitalKhatt's engine drew in [rgb] (0xRRGGBB), or null.
  static TajweedRule? ofDigitalKhatt(int rgb) {
    for (final r in values) {
      if (r.engine == rgb) return r;
    }
    return null;
  }

  /// Quran Foundation's 18 rule classes onto Quran.com's key. Merged letters
  /// without ghunnah are grey, as Quran.com's "silent letter" (edgham) is.
  static const _quranFoundation = {
    'slnt': silent,
    'ham_wasl': silent,
    'laam_shamsiyah': silent,
    'idgham_wo_ghunnah': silent,
    'idgham_mutajanisayn': silent,
    'idgham_mutaqaribayn': silent,
    'ghunnah': ghunnah,
    'ikhafa': ghunnah,
    'ikhafa_shafawi': ghunnah,
    'idgham_ghunnah': ghunnah,
    'idgham_shafawi': ghunnah,
    'iqlab': ghunnah,
    'qalaqah': qalqalah,
    'madda_normal': madd2,
    'madda_permissible': madd246,
    'madda_obligatory_mottasel': madd45,
    'madda_obligatory_monfasel': madd45,
    'madda_necessary': madd6,
  };

  static TajweedRule? ofQuranFoundation(String name) => _quranFoundation[name];
}

/// One rule over [start, end) of an ayah's stored text.
typedef TajweedSpan = ({int start, int end, TajweedRule rule});

/// A run of an ayah's text with the rules covering it (empty: plain ink).
/// The colour is the narrowest covering rule's, so a letter that carries two
/// rules shows the one closest to it; tapping lists them all.
typedef TajweedRun = ({String text, List<TajweedRule> rules});

List<TajweedRun> tajweedRuns(String text, List<TajweedSpan> spans) {
  final cuts = {0, text.length};
  for (final s in spans) {
    cuts
      ..add(s.start.clamp(0, text.length))
      ..add(s.end.clamp(0, text.length));
  }
  final points = cuts.toList()..sort();
  final runs = <TajweedRun>[];
  for (var i = 0; i + 1 < points.length; i++) {
    final a = points[i], b = points[i + 1];
    final covering = spans.where((s) => s.start <= a && s.end >= b).toList()
      ..sort((x, y) => (x.end - x.start).compareTo(y.end - y.start));
    final rules = {for (final s in covering) s.rule}.toList();
    final run = (text: text.substring(a, b), rules: rules);
    // Merge with the previous run when the rules are the same.
    if (runs.isNotEmpty && _sameRules(runs.last.rules, rules)) {
      final last = runs.removeLast();
      runs.add((text: last.text + run.text, rules: rules));
    } else {
      runs.add(run);
    }
  }
  return runs;
}

bool _sameRules(List<TajweedRule> a, List<TajweedRule> b) =>
    a.length == b.length && a.indexed.every((e) => b[e.$1] == e.$2);

/// Quran Foundation's rules for one surah in [script] (uthmani or qpc-hafs),
/// by ayah id. Empty when the installed pack predates them.
final tajweedOfSurahProvider =
    FutureProvider.family<Map<int, List<TajweedSpan>>, (String, int)>((
      ref,
      key,
    ) async {
      final db = ref.watch(quranDbProvider);
      if (db == null) return const {};
      try {
        final names = {
          for (final r in await db.tajweedRules().get()) r.ruleId: r.name,
        };
        final out = <int, List<TajweedSpan>>{};
        for (final row in await db.tajweedOfSurah(key.$1, key.$2).get()) {
          out[row.ayahId] = [
            for (final item in row.spans.split(' ')) ?_span(item, names),
          ];
        }
        return out;
      } on Object {
        return const {}; // a pack from before tajweed rules
      }
    });

TajweedSpan? _span(String item, Map<int, String> names) {
  final p = item.split(':');
  final rule = TajweedRule.ofQuranFoundation(names[int.parse(p[2])] ?? '');
  if (rule == null) return null;
  return (start: int.parse(p[0]), end: int.parse(p[1]), rule: rule);
}

/// A colour key example: the word(s), their own rule spans, and a short
/// bundled clip of Husary reciting them.
typedef TajweedExample = ({
  int surah,
  int ayah,
  String text,
  List<TajweedSpan> spans,
  String clip,
});

final tajweedExamplesProvider =
    FutureProvider<Map<TajweedRule, TajweedExample>>((ref) async {
      final json = jsonDecode(
        await rootBundle.loadString('assets/audio/tajweed/examples.json'),
      ) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          TajweedRule.values.byName(key): (
            surah: value['surah'] as int,
            ayah: value['ayah'] as int,
            text: value['text'] as String,
            spans: [
              for (final s in value['spans'] as List)
                if (TajweedRule.ofQuranFoundation(s[2] as String) case final r?)
                  (start: s[0] as int, end: s[1] as int, rule: r),
            ],
            clip: value['clip'] as String,
          ),
      };
    });
