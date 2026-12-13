import 'package:dk_mushaf/dk_mushaf.dart' show DkShaper;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/segmented_control.dart';
import '../../data/choices/choices.dart';
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import 'choice_sheet.dart';
import 'dk_ayah_text.dart';
import 'mushaf_screen.dart' show dkShaperProvider;
import 'quran_display.dart';
import 'quran_sheet.dart';
import 'reader_screen.dart' show AyahBody;
import 'reading_settings.dart';
import 'tajweed_sheets.dart';

/// Reading settings (Figma 20d): a live preview of [preview], translation,
/// text sizes and theme. Changes apply instantly and are remembered.
Future<void> showReadingSettings(
  BuildContext context, {
  required AyatOfSurahResult preview,
}) => showQuranSheet<void>(
  reader: true,
  context: context,
  title: AppLocalizations.of(context).readerSettings,
  action: AppLocalizations.of(context).readerDone,
  builder: (_) => _ReadingSettingsSheet(preview: preview),
);

class _ReadingSettingsSheet extends ConsumerWidget {
  const _ReadingSettingsSheet({required this.preview});
  final AyatOfSurahResult preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final s = ref.watch(readingSettingsProvider);
    Map<int, String> texts(String script) =>
        ref.watch(scriptTextsProvider(script)).value ?? const {};
    final dkTexts = ref.watch(dkAyahTextsProvider).value ?? const {};
    final shaper = ref.watch(dkShaperProvider).value;
    // A font is offered once the installed pack has the text it draws.
    final fonts = [
      for (final f in QuranFont.values)
        if ((f.script == 'uthmani' || texts(f.script).isNotEmpty) &&
            (!f.ownEngine ||
                (shaper != null && dkTexts.containsKey(preview.a.ayahId))))
          f,
    ];
    final notifier = ref.read(readingSettingsProvider.notifier);
    final theme = s.themeFor(Theme.of(context).brightness);
    final p = ReaderPalette.of(theme);

    Widget overline(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: t.text.overline.copyWith(color: c.muted),
      ),
    );
    // A chosen item, opening its list.
    Widget pick(
      String label,
      Choice choice,
      String? pack,
      VoidCallback onTap,
    ) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(choice.name, style: t.text.labelL.copyWith(color: c.ink)),
      subtitle: Text(
        [
          if (choice.language.isNotEmpty) choice.language,
          choice.credit,
        ].join(' · '),
        style: t.text.caption.copyWith(color: c.muted),
      ),
      trailing: ChoicePackStatus(pack: pack),
      onTap: onTap,
    );
    Widget slider(
      String label,
      double value,
      (double, double) range,
      Widget small,
      Widget large,
      ValueChanged<double> onChanged,
    ) => Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: t.text.labelL.copyWith(color: c.ink)),
        ),
        small,
        Expanded(
          child: Slider(
            value: value,
            min: range.$1,
            max: range.$2,
            divisions: ((range.$2 - range.$1) / 2).round(),
            label: label,
            activeColor: c.accent,
            inactiveColor: c.line,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onChanged(v);
            },
          ),
        ),
        large,
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: easeOutStrong,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: AyahBody(
              row: preview,
              palette: p,
              settings: s,
              maxArabicLines: 3,
              allowTajweed: true,
            ),
          ),
          overline(l.readerTranslation),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l.readerShowTranslation,
              style: t.text.labelL.copyWith(color: c.ink),
            ),
            value: s.showTranslation,
            activeTrackColor: c.accent,
            onChanged: (v) =>
                notifier.update((x) => x.copyWith(showTranslation: v)),
          ),
          pick(
            l.readerTranslationPick,
            choiceOf(translationChoices, s.translation),
            translationPack(s.translation),
            () => showChoiceSheet(
              context,
              title: l.readerTranslationPick,
              choices: translationChoices,
              selected: s.translation,
              packOf: translationPack,
              onPick: (id) =>
                  notifier.update((x) => x.copyWith(translation: id)),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l.readerTransliteration,
              style: t.text.labelL.copyWith(color: c.ink),
            ),
            value: s.transliteration,
            activeTrackColor: c.accent,
            onChanged: (v) =>
                notifier.update((x) => x.copyWith(transliteration: v)),
          ),
          overline(l.readerReciter),
          pick(
            l.readerReciter,
            choiceOf(reciterChoices, s.reciter),
            reciterPack(s.reciter),
            () => showChoiceSheet(
              context,
              title: l.readerReciter,
              choices: reciterChoices,
              selected: s.reciter,
              packOf: reciterPack,
              onPick: (id) => notifier.update((x) => x.copyWith(reciter: id)),
            ),
          ),
          overline(l.readerTextSize),
          slider(
            l.readerArabic,
            s.arabicSize,
            ReadingSettings.arabicRange,
            Text(
              'ع',
              style: t.text.arabicM.copyWith(
                color: c.muted,
                fontSize: 14,
                height: 1,
              ),
            ),
            Text(
              'ع',
              style: t.text.arabicM.copyWith(
                color: c.ink,
                fontSize: 24,
                height: 1,
              ),
            ),
            (v) => notifier.update((x) => x.copyWith(arabicSize: v)),
          ),
          slider(
            l.readerTranslation,
            s.translationSize,
            ReadingSettings.translationRange,
            Text('A', style: t.text.caption.copyWith(color: c.muted)),
            Text(
              'A',
              style: t.text.labelL.copyWith(color: c.ink, fontSize: 20),
            ),
            (v) => notifier.update((x) => x.copyWith(translationSize: v)),
          ),
          if (s.view == ReaderView.ayah) ...[
            overline(l.readerTajweed),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l.readerTajweedColours,
                style: t.text.labelL.copyWith(color: c.ink),
              ),
              value: s.ayahTajweed,
              activeTrackColor: c.accent,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                notifier.update((x) => x.copyWith(ayahTajweed: v));
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: c.accent,
                ),
                icon: const Icon(Icons.info_outline_rounded, size: 18),
                label: Text(l.readerColourKey),
                // One key; the caption says whose rules colour this font.
                onPressed: () => showTajweedKey(
                  context,
                  caption: s.font.ownEngine
                      ? l.mushafPrinting
                      : l.tajweedQuranFoundation,
                ),
              ),
            ),
          ],
          overline(l.readerFont),
          // Each option shows the start of the preview ayah in that font,
          // two to a row.
          Column(
            spacing: 10,
            children: [
              for (var i = 0; i < fonts.length; i += 2)
                Row(
                  spacing: 10,
                  children: [
                    for (final f in fonts.skip(i).take(2))
                      Expanded(
                        child: _FontOption(
                          font: f,
                          sample: QuranDisplay(f, texts(f.script))
                              .text(preview.a.ayahId, preview.a.textUthmani)
                              .split(' ')
                              .take(3)
                              .join(' '),
                          dkSample: f.ownEngine && shaper != null
                              ? (
                                  shaper: shaper,
                                  ayahId: preview.a.ayahId,
                                  text: dkTexts[preview.a.ayahId]!
                                      .split(' ')
                                      .take(3)
                                      .join(' '),
                                )
                              : null,
                          selected: s.font == f,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            notifier.update((x) => x.copyWith(font: f));
                          },
                        ),
                      ),
                    if (fonts.length - i == 1) const Spacer(),
                  ],
                ),
            ],
          ),
          overline(l.readerView),
          SegmentedControl<ReaderView>(
            segments: [
              (value: ReaderView.ayah, label: l.readerViewAyah),
              (value: ReaderView.page, label: l.readerViewPage),
            ],
            selected: s.view,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              notifier.update((x) => x.copyWith(view: v));
            },
          ),
          overline(l.readerTheme),
          Row(
            spacing: 12,
            children: [
              for (final (value, label) in [
                (ReaderTheme.light, l.readerLight),
                (ReaderTheme.sepia, l.readerSepia),
                (ReaderTheme.dark, l.readerDark),
              ])
                Expanded(
                  child: _ThemeCard(
                    theme: value,
                    label: label,
                    selected: theme == value,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.update((x) => x.copyWith(theme: value));
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: notifier.reset,
              child: Text(
                l.readerReset,
                style: t.text.labelM.copyWith(color: c.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ReaderTheme theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final p = ReaderPalette.of(theme);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          spacing: 6,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 60,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? c.accent : c.line,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 5,
                children: [
                  for (final w in [0.8, 0.55, 0.65])
                    FractionallySizedBox(
                      widthFactor: w,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: p.ink.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              label,
              style: (selected ? t.text.labelM : t.text.caption).copyWith(
                color: c.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontOption extends StatelessWidget {
  const _FontOption({
    required this.font,
    required this.sample,
    required this.selected,
    required this.onTap,
    this.dkSample,
  });
  final QuranFont font;
  final String sample;

  /// For DigitalKhatt: the sample drawn by its engine.
  final ({DkShaper shaper, int ayahId, String text})? dkSample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Semantics(
      button: true,
      selected: selected,
      label: font.family,
      excludeSemantics: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? c.accent : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              spacing: 4,
              children: [
                SizedBox(
                  height: 48,
                  child: switch (dkSample) {
                    final dk? => Center(
                      child: DkAyahText(
                        shaper: dk.shaper,
                        ayahId: -dk.ayahId, // its own cache entry
                        text: dk.text,
                        ayah: 0,
                        fontSize: 22,
                        ink: c.ink,
                        label: sample,
                        maxLines: 1,
                        tajweed: false,
                        withEnd: false,
                      ),
                    ),
                    null => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        sample,
                        maxLines: 1,
                        textDirection: TextDirection.rtl,
                        style: t.text.arabicM.copyWith(
                          fontFamily: font.family,
                          color: c.ink,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  },
                ),
                Text(
                  font.family,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: t.text.caption.copyWith(
                    color: selected ? c.accent : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
