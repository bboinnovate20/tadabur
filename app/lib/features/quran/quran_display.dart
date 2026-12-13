import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/quran/quran_providers.dart';
import 'quran_text.dart';
import 'reading_settings.dart';

/// How Quran text is drawn in the chosen font: which text, in which font,
/// and with which end-of-ayah sign. Text and font always go together:
/// Uthmanic Hafs draws only QPC Hafs text, the other fonts only Uthmani.
class QuranDisplay {
  const QuranDisplay(this.font, [this._texts = const {}]);

  /// The font in use: the chosen one, or a stand-in while the chosen one's
  /// text isn't in the installed pack yet.
  final QuranFont font;

  /// [textFont]'s own script text (empty for Uthmani, which comes with the
  /// ayah rows).
  final Map<int, String> _texts;

  /// The font for plain text: DigitalKhatt is drawn by its own engine in the
  /// reader only, so Uthmanic Hafs stands in for it elsewhere, with its own
  /// QPC Hafs text (Scheherazade New and Uthmani if the pack has none).
  QuranFont get textFont => !font.ownEngine
      ? font
      : _texts.isEmpty
      ? QuranFont.scheherazade
      : QuranFont.uthmanicHafs;

  /// The pack script [text] comes from (its tajweed rules use the same one).
  String get script => textFont.script;

  /// The ayah's text for [textFont]. [uthmani] is the pack's Uthmani text.
  /// Same length as the stored text, so tajweed offsets still apply.
  String text(int ayahId, String uthmani) => textFont.script == 'uthmani'
      ? quranForDisplay(uthmani)
      : _texts[ayahId] ?? quranForDisplay(uthmani);

  /// The end-of-ayah sign with its number, in [textFont]'s own form.
  String end(int ayah) => textFont.ayahEnd(ayah);

  TextStyle style(TextStyle base) => base.copyWith(fontFamily: textFont.family);
}

final quranDisplayProvider = Provider<QuranDisplay>((ref) {
  final font = ref.watch(readingSettingsProvider).font;
  if (font.script == 'uthmani') return QuranDisplay(font);
  // DigitalKhatt's stand-in (Uthmanic Hafs) draws the QPC Hafs text.
  final script = font.ownEngine ? 'qpc-hafs' : font.script;
  final texts = ref.watch(scriptTextsProvider(script)).value ?? const {};
  if (font.ownEngine) return QuranDisplay(font, texts);
  if (texts.isNotEmpty) return QuranDisplay(font, texts);
  // An older pack without this font's text: Uthmanic Hafs if it has QPC
  // Hafs, else Scheherazade New with the Uthmani text.
  final qpc = ref.watch(qpcHafsTextsProvider).value ?? const {};
  return qpc.isEmpty
      ? const QuranDisplay(QuranFont.scheherazade)
      : QuranDisplay(QuranFont.uthmanicHafs, qpc);
});
