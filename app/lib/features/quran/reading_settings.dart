import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../design_system/tokens.g.dart';
import '../../design_system/tokens_ext.dart';
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;

/// Reader themes. Light and Dark use the app's palettes; Sepia is the reader's
/// own warm paper.
enum ReaderTheme { light, sepia, dark }

/// How the Quran is read: ayah by ayah (catalog text) or as mushaf pages
/// (DigitalKhatt 1441).
enum ReaderView { ayah, page }

/// The reader's colours for one [ReaderTheme].
@immutable
class ReaderPalette {
  const ReaderPalette({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.accentsoft,
    required this.onaccent,
    required this.gold,
    required this.goldsoft,
    required this.goldink,
    required this.brightness,
  });

  factory ReaderPalette.of(ReaderTheme theme) => switch (theme) {
    ReaderTheme.light => ReaderPalette._from(
      tadabrLightColors,
      Brightness.light,
    ),
    ReaderTheme.dark => ReaderPalette._from(tadabrDarkColors, Brightness.dark),
    ReaderTheme.sepia => const ReaderPalette(
      bg: Color(0xFFF4ECD8),
      surface: Color(0xFFFBF6EA),
      ink: Color(0xFF3B2F1E),
      muted: Color(0xFF7A6A55),
      line: Color(0xFFE6DAC0),
      accent: Color(0xFF7A5A2E),
      accentsoft: Color(0xFFEFE2C4),
      onaccent: Color(0xFFFFFFFF),
      gold: Color(0xFFC9A44C),
      goldsoft: Color(0xFFF1E4C0),
      goldink: Color(0xFF6F561A),
      brightness: Brightness.light,
    ),
  };

  /// The app's own colours, in the theme picked (Tahajjud, Fajr Clay, …):
  /// for sheets and options outside the reader, so they match the screen.
  factory ReaderPalette.app(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return ReaderPalette(
      bg: ScreenTint.bg(context),
      surface: ScreenTint.card(context),
      ink: c.ink,
      muted: c.muted,
      line: ScreenTint.edge(context),
      accent: c.accent,
      accentsoft: c.accentsoft,
      onaccent: c.onaccent,
      gold: c.gold,
      goldsoft: c.goldsoft,
      goldink: c.goldink,
      brightness: t.brightness,
    );
  }

  factory ReaderPalette._from(TadabrColorTokens c, Brightness b) =>
      ReaderPalette(
        bg: c.bg,
        surface: c.surface,
        ink: c.ink,
        muted: c.muted,
        line: c.line,
        accent: c.accent,
        accentsoft: c.accentsoft,
        onaccent: c.onaccent,
        gold: c.gold,
        goldsoft: c.goldsoft,
        goldink: c.goldink,
        brightness: b,
      );

  final Color bg, surface, ink, muted, line, accent, accentsoft, onaccent;
  final Color gold, goldsoft, goldink;
  final Brightness brightness;
}

/// The Arabic font for Quran text (ayah by ayah, player, search, bookmarks).
/// The mushaf page view always uses DigitalKhatt.
///
/// Uthmanic Hafs (King Fahd Complex) is made for QF's QPC Hafs text, not the
/// catalog's Uthmani text (it draws U+06DF, the round sukun on a silent alif,
/// as a standalone symbol). So it always draws the pack's `qpc-hafs` script,
/// never Uthmani: see [QuranDisplay] and notes/quran-fonts.md.
/// DigitalKhatt is the default (25 Nov 2026); until its text and shaper are
/// ready, Uthmanic Hafs stands in with its own QPC Hafs text.
enum QuranFont {
  scheherazade('Scheherazade New'),
  uthmanicHafs('Uthmanic Hafs', script: 'qpc-hafs'),
  indoPak('IndoPak', script: 'indopak', endInText: true),
  digitalKhatt('DigitalKhatt', ownEngine: true);

  const QuranFont(
    this.family, {
    this.script = 'uthmani',
    this.ownEngine = false,
    this.endInText = false,
  });
  final String family;

  /// The pack script this font draws: each font only ever gets the text it
  /// is made for (Uthmanic Hafs: QPC Hafs; IndoPak: QuranWBW's IndoPak v5 text).
  final String script;

  /// Draws the QPC Hafs script instead of Uthmani.
  bool get qpcHafs => script == 'qpc-hafs';

  /// Drawn by the mushaf's engine (its 1441 text, its own tajweed colours)
  /// in the reader. Elsewhere (player, search, bookmarks) Uthmanic Hafs stands in.
  final bool ownEngine;

  /// The text already ends with the font's own numbered end sign (QuranWBW's
  /// IndoPak v5), so no sign is added: it shows exactly as QuranWBW does.
  final bool endInText;

  /// The end-of-ayah sign with its number, kept on the ayah's last line.
  /// Uthmanic Hafs draws the ornament around plain digits (as in QPC Hafs
  /// text); the others around U+06DD and the digits.
  String ayahEnd(int ayah) =>
      endInText ? '' : '\u00A0${qpcHafs ? '' : '\u06DD'}${arabicDigits(ayah)}';
}

/// Arabic-Indic digits (٠–٩) for [n].
String arabicDigits(int n) => '$n'
    .split('')
    .map((d) => String.fromCharCode(0x0660 + int.parse(d)))
    .join();

/// Under each ayah in the audio player.
enum PlayerLine { none, translation, transliteration }

@immutable
class ReadingSettings {
  const ReadingSettings({
    this.showTranslation = true,
    this.arabicSize = defaultArabicSize,
    this.translationSize = defaultTranslationSize,
    this.theme,
    this.view = ReaderView.ayah,
    this.tajweed = true,
    this.ayahTajweed = false,
    this.fullScreen = false,
    this.font = QuranFont.digitalKhatt,
    this.translation = 'saheeh',
    this.transliteration = false,
    this.reciter = 'husary',
    this.tafsir = 'ibn-kathir-en',
    this.playerLine = PlayerLine.none,
  });

  /// Chosen from data/choices/choices.dart.
  final String translation, reciter, tafsir;

  /// The transliteration between the Arabic and the translation.
  final bool transliteration;

  /// What the audio player shows under each ayah's Arabic.
  final PlayerLine playerLine;

  static const defaultArabicSize = 30.0, defaultTranslationSize = 15.0;
  static const arabicRange = (22.0, 48.0), translationRange = (13.0, 24.0);

  final bool showTranslation;
  final double arabicSize, translationSize;

  /// Null until the person picks one: the reader then uses Sepia (the
  /// default since 24 Nov 2026), whatever the app's light or dark mode.
  final ReaderTheme? theme;
  final ReaderView view;

  /// Tajweed colours in the mushaf page view.
  final bool tajweed;

  /// Tajweed colours in the ayah-by-ayah view, in any [font]: DigitalKhatt's
  /// own, or Quran Foundation's rules for the others.
  final bool ayahTajweed;

  /// The mushaf page view hides everything but the page.
  final bool fullScreen;

  final QuranFont font;

  ReaderTheme themeFor(Brightness appBrightness) => theme ?? ReaderTheme.sepia;

  ReadingSettings copyWith({
    bool? showTranslation,
    double? arabicSize,
    double? translationSize,
    ReaderTheme? theme,
    ReaderView? view,
    bool? tajweed,
    bool? ayahTajweed,
    bool? fullScreen,
    QuranFont? font,
    String? translation,
    bool? transliteration,
    String? reciter,
    String? tafsir,
    PlayerLine? playerLine,
  }) => ReadingSettings(
    showTranslation: showTranslation ?? this.showTranslation,
    arabicSize: arabicSize ?? this.arabicSize,
    translationSize: translationSize ?? this.translationSize,
    theme: theme ?? this.theme,
    view: view ?? this.view,
    tajweed: tajweed ?? this.tajweed,
    ayahTajweed: ayahTajweed ?? this.ayahTajweed,
    fullScreen: fullScreen ?? this.fullScreen,
    font: font ?? this.font,
    translation: translation ?? this.translation,
    transliteration: transliteration ?? this.transliteration,
    reciter: reciter ?? this.reciter,
    tafsir: tafsir ?? this.tafsir,
    playerLine: playerLine ?? this.playerLine,
  );

  Map<String, Object?> toJson() => {
    'showTranslation': showTranslation,
    'arabicSize': arabicSize,
    'translationSize': translationSize,
    'theme': theme?.name,
    'view': view.name,
    'tajweed': tajweed,
    'ayahTajweed': ayahTajweed,
    'fullScreen': fullScreen,
    'font': font.name,
    'translation': translation,
    'transliteration': transliteration,
    'reciter': reciter,
    'tafsir': tafsir,
    'playerLine': playerLine.name,
  };

  static ReadingSettings fromJson(Map<String, dynamic> j) => ReadingSettings(
    showTranslation: j['showTranslation'] as bool? ?? true,
    arabicSize: (j['arabicSize'] as num?)?.toDouble() ?? defaultArabicSize,
    translationSize:
        (j['translationSize'] as num?)?.toDouble() ?? defaultTranslationSize,
    theme: ReaderTheme.values.asNameMap()[j['theme']],
    view: ReaderView.values.asNameMap()[j['view']] ?? ReaderView.ayah,
    tajweed: j['tajweed'] as bool? ?? true,
    ayahTajweed: j['ayahTajweed'] as bool? ?? false,
    fullScreen: j['fullScreen'] as bool? ?? false,
    font: QuranFont.values.asNameMap()[j['font']] ?? QuranFont.digitalKhatt,
    translation: j['translation'] as String? ?? 'saheeh',
    transliteration: j['transliteration'] as bool? ?? false,
    reciter: j['reciter'] as String? ?? 'husary',
    tafsir: j['tafsir'] as String? ?? 'ibn-kathir-en',
    playerLine:
        PlayerLine.values.asNameMap()[j['playerLine']] ?? PlayerLine.none,
  );
}

/// Reading settings, applied instantly and remembered across the app.
class ReadingSettingsNotifier extends Notifier<ReadingSettings> {
  static const storageKey = 'reader.settings';

  @override
  ReadingSettings build() {
    final raw = ref.read(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return const ReadingSettings();
    try {
      return ReadingSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return const ReadingSettings();
    }
  }

  void update(ReadingSettings Function(ReadingSettings) change) {
    state = change(state);
    ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode(state.toJson()));
  }

  void reset() {
    state = const ReadingSettings();
    ref.read(sharedPreferencesProvider).remove(storageKey);
  }
}

final readingSettingsProvider =
    NotifierProvider<ReadingSettingsNotifier, ReadingSettings>(
      ReadingSettingsNotifier.new,
    );

/// Whether the "Long-press any ayah for options" hint was closed.
class ReaderHintNotifier extends Notifier<bool> {
  static const storageKey = 'reader.hintClosed';

  String get key => storageKey;

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(key) ?? false;

  void close() {
    state = true;
    ref.read(sharedPreferencesProvider).setBool(key, true);
  }
}

final readerHintClosedProvider = NotifierProvider<ReaderHintNotifier, bool>(
  ReaderHintNotifier.new,
);

/// Whether the mushaf's "Swipe to turn the page" walkthrough was closed.
class MushafHintNotifier extends ReaderHintNotifier {
  static const mushafKey = 'mushaf.hintClosed';

  @override
  String get key => mushafKey;
}

final mushafHintClosedProvider = NotifierProvider<MushafHintNotifier, bool>(
  MushafHintNotifier.new,
);
