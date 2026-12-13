import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/fonts/script_font_providers.dart';
import '../../data/fonts/script_fonts.dart';
import '../../design_system/tokens_ext.dart';

/// Sample text for each script, generated from the catalog by
/// tool/gen_script_samples.py (never typed by hand).
final scriptSamplesProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString(
    'assets/fixtures/script_samples.json',
  );
  return jsonDecode(raw) as Map<String, dynamic>;
});

/// Debug section: download each on-demand script font and see it render.
class ScriptFontsSection extends StatelessWidget {
  const ScriptFontsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [for (final font in scriptFonts) _ScriptCard(font: font)],
    );
  }
}

class _ScriptCard extends ConsumerWidget {
  const _ScriptCard({required this.font});

  final ScriptFont font;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final unavailable = font.availability == ScriptAvailability.unavailable;
    final state = unavailable
        ? null
        : ref.watch(scriptFontProvider(font.id)).value;
    final notifier = unavailable
        ? null
        : ref.read(scriptFontProvider(font.id).notifier);
    final kb = (font.sizeBytes / 1024).round();

    return Container(
      margin: EdgeInsets.only(bottom: t.space.m),
      padding: EdgeInsets.all(t.space.l),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(t.radius.card),
        boxShadow: t.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  font.name,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
              ),
              if (font.availability == ScriptAvailability.previewOnly)
                _Tag(label: 'Preview only', color: c.goldsoft, ink: c.goldink),
              if (unavailable)
                _Tag(
                  label: 'Not available yet',
                  color: c.accentsoft,
                  ink: c.muted,
                ),
            ],
          ),
          SizedBox(height: t.space.xs),
          Text(
            font.description,
            style: t.text.caption.copyWith(color: c.muted),
          ),
          SizedBox(height: t.space.m),
          switch (state) {
            null => const SizedBox.shrink(),
            FontNotDownloaded() => FilledButton.icon(
              onPressed: notifier!.download,
              icon: const Icon(Icons.download_rounded),
              label: Text('Download · $kb KB'),
            ),
            FontDownloading(:final progress) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  color: c.accent,
                  backgroundColor: c.accentsoft,
                ),
                SizedBox(height: t.space.xs),
                Text(
                  'Downloading ${(progress * 100).round()}%',
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ],
            ),
            FontFailed(:final message) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: t.text.caption.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                SizedBox(height: t.space.s),
                OutlinedButton(
                  onPressed: notifier!.download,
                  child: const Text('Try again'),
                ),
              ],
            ),
            FontReady() => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Sample(font: font),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: notifier!.remove,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove download'),
                  ),
                ),
              ],
            ),
          },
          if (font.note != null) ...[
            SizedBox(height: t.space.s),
            Text(font.note!, style: t.text.caption.copyWith(color: c.muted)),
          ],
          SizedBox(height: t.space.xs),
          Text(font.credit, style: t.text.caption.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}

class _Sample extends ConsumerWidget {
  const _Sample({required this.font});

  final ScriptFont font;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final samples = ref.watch(scriptSamplesProvider).value;
    if (samples == null) return const SizedBox(height: 48);

    // QCF V4: each line of the page is one string of glyph codes for that page's font.
    final v4 = samples['v4'] as Map<String, dynamic>;
    final lines = (v4['lines'] as List).cast<Map<String, dynamic>>();
    return Container(
      padding: EdgeInsets.symmetric(vertical: t.space.m),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(t.radius.card),
      ),
      child: Column(
        children: [
          // A mushaf line never wraps: scale it down to the card width instead.
          for (final line in lines)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                line['text'] as String,
                maxLines: 1,
                softWrap: false,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: v4PageFamily(v4['page'] as int),
                  fontSize: 26,
                  height: 1.9,
                  color: c.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, required this.ink});

  final String label;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: t.space.s,
        vertical: t.space.xs,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(t.radius.pill),
      ),
      child: Text(label, style: t.text.overline.copyWith(color: ink)),
    );
  }
}
