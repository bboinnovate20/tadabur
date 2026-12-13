import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/quran/quran_providers.dart';
import 'dk_ayah_text.dart';
import 'mushaf_screen.dart' show dkShaperProvider;
import 'quran_display.dart';
import 'reading_settings.dart';

/// An ayah's Arabic, centred, for the audio player and share cards: IndoPak
/// when it is the chosen font, otherwise DigitalKhatt with its 1441 text.
/// Each font only gets its own text. Until that text (or DigitalKhatt's
/// engine) is ready, the reader's font stands in ([quranDisplayProvider]).
class QuranAyahArabic extends ConsumerWidget {
  const QuranAyahArabic({
    super.key,
    required this.ayahId,
    required this.ayah,
    required this.uthmani,
    required this.fontSize,
    required this.color,
    this.height = 1.9,
  });

  final int ayahId, ayah;

  /// The pack's Uthmani text: the stand-in's source, and what screen readers
  /// get.
  final String uthmani;
  final double fontSize;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = TextStyle(fontSize: fontSize, color: color, height: height);
    if (ref.watch(readingSettingsProvider).font == QuranFont.indoPak) {
      final text = ref
          .watch(scriptTextsProvider(QuranFont.indoPak.script))
          .value?[ayahId];
      if (text != null) {
        return Text(
          text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: style.copyWith(fontFamily: QuranFont.indoPak.family),
        );
      }
    } else if (ref.watch(dkAyahTextsProvider).value?[ayahId] case final text?) {
      if (ref.watch(dkShaperProvider).value case final shaper?) {
        return DkAyahText(
          shaper: shaper,
          ayahId: ayahId,
          text: text,
          ayah: ayah,
          fontSize: fontSize,
          ink: color,
          label: uthmani,
          tajweed: false,
          withEnd: false,
          justify: false,
          centre: true,
        );
      }
    }
    final display = ref.watch(quranDisplayProvider);
    return Text(
      display.text(ayahId, uthmani),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: display.style(style),
    );
  }
}
