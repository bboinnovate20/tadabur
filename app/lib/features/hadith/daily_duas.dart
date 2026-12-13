import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/quran/quran_providers.dart' show quranPassageProvider;
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cards/card_screens.dart' show duaCardItem;
import '../quran/ayah_options.dart' show showTextOptions;

/// Daily duas (Hisn al-Muslim, sunnah.com): occasions → their duas → one dua.
/// Hisn's own words show as received; a Quran passage inside a dua shows the
/// Quran pack's words, between ornate brackets in the accent colour.

/// The occasions, in the book's order (inside the Duas tab).
class DailyOccasions extends ConsumerWidget {
  const DailyOccasions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final occasions =
        ref.watch(dailyOccasionsProvider).value ?? const <DailyOccasionData>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final o in occasions)
          _Row(
            title: o.nameEn,
            arabic: o.nameAr,
            sub: l.duaCount(o.duaCount),
            onTap: () => context.push('/hadith/daily/${o.occasionId}'),
          ),
        Text(l.dailyCredit, style: t.text.caption.copyWith(color: c.muted)),
      ],
    );
  }
}

/// One occasion's duas.
class DailyOccasionScreen extends ConsumerWidget {
  const DailyOccasionScreen({super.key, required this.occasion});
  final int occasion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final name = ref
        .watch(dailyOccasionsProvider)
        .value
        ?.where((o) => o.occasionId == occasion)
        .firstOrNull
        ?.nameEn;
    final duas =
        ref.watch(dailyOfOccasionProvider(occasion)).value ??
        const <DailyDuaData>[];
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(name ?? '', style: t.text.displayM.copyWith(color: c.ink)),
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        itemCount: duas.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final d = duas[i];
          return DuaListItem(
            arabic: DailyArabic(n: d.n, maxLines: 4),
            translation: d.translation,
            onTap: () => context.push('/hadith/daily/dua/${d.n}'),
          );
        },
      ),
    );
  }
}

/// One daily dua: who said it, the Arabic, transliteration, translation and
/// reference.
class DailyDuaScreen extends ConsumerWidget {
  const DailyDuaScreen({super.key, required this.n});
  final String n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final d = ref.watch(dailyDuaProvider(n)).value;
    final arabic = ref.watch(dailyArabicTextProvider(n)).value ?? '';
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(backgroundColor: ScreenTint.bg(context)),
      body: d == null
          ? const SizedBox.shrink()
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.viewPaddingOf(context).bottom + 24,
              ),
              children: [
                // A tap: save, share, copy or add it to a dua card.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showTextOptions(
                    context,
                    arabic: arabic,
                    translation: d.translation,
                    reference: d.reference,
                    saveKind: 'daily',
                    saveRef: n,
                    cardItem: duaCardItem('daily', n),
                    quote: DailyArabic(n: n, maxLines: 3),
                  ),
                  child: DecoratedBox(
                    decoration: ScreenTint.cardDecoration(context),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          if (d.introEn.isNotEmpty)
                            Text(
                              d.introEn,
                              style: t.text.bodyM.copyWith(color: c.muted),
                            ),
                          DailyArabic(n: n, fontSize: 28),
                          if (d.translit.isNotEmpty)
                            Text(
                              d.translit,
                              style: t.text.bodyM.copyWith(
                                color: c.muted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          Text(
                            d.translation,
                            style: t.text.bodyL.copyWith(color: c.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l.dailyReference,
                  style: t.text.overline.copyWith(color: c.muted),
                ),
                const SizedBox(height: 6),
                Text(d.reference, style: t.text.bodyM.copyWith(color: c.ink)),
                const SizedBox(height: 16),
                Text(
                  l.dailyCredit,
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ],
            ),
    );
  }
}

/// A daily dua's Arabic: Hisn's words, and Quran passages from the Quran pack.
/// A daily dua's Arabic as plain text (Quran passages in ﴿ ﴾), to share or
/// copy.
final dailyArabicTextProvider = FutureProvider.family<String, String>((
  ref,
  n,
) async {
  final parts = await ref.watch(dailyPartsProvider(n).future);
  final out = <String>[];
  for (final p in parts) {
    final text = p.text$;
    if (text != null) {
      out.add(text);
      continue;
    }
    final words = await ref.watch(
      quranPassageProvider((p.ayahFrom!, p.posFrom!, p.ayahTo!, p.posTo!))
          .future,
    );
    out.add('﴿$words﴾');
  }
  return out.join(' ');
});

class DailyArabic extends ConsumerWidget {
  const DailyArabic({
    super.key,
    required this.n,
    this.maxLines,
    this.fontSize = 23,
  });
  final String n;
  final int? maxLines;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final parts =
        ref.watch(dailyPartsProvider(n)).value ?? const <DailyPartData>[];
    final spans = <InlineSpan>[];
    for (final p in parts) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: ' '));
      final text = p.text$;
      if (text != null) {
        spans.add(TextSpan(text: text));
        continue;
      }
      final words =
          ref
              .watch(
                quranPassageProvider((
                  p.ayahFrom!,
                  p.posFrom!,
                  p.ayahTo!,
                  p.posTo!,
                )),
              )
              .value ??
          '';
      spans.add(
        TextSpan(
          text: '﴿$words﴾',
          style: TextStyle(color: c.accent),
        ),
      );
    }
    return Text.rich(
      TextSpan(children: spans),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: t.text.arabicM.copyWith(
        color: c.ink,
        fontSize: fontSize,
        height: 1.9,
      ),
    );
  }
}

/// A dua in a list: its Arabic, the translation under it (when there is one)
/// and a chevron to its detail.
class DuaListItem extends StatelessWidget {
  const DuaListItem({
    super.key,
    required this.arabic,
    required this.translation,
    required this.onTap,
    this.trailing = Icons.chevron_right_rounded,
  });
  final Widget arabic;
  final String? translation;
  final VoidCallback onTap;
  final IconData trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
          decoration: ScreenTint.cardDecoration(context),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    arabic,
                    if (translation != null && translation!.isNotEmpty)
                      Text(
                        translation!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: t.text.bodyM.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
              Icon(trailing, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.arabic,
    required this.sub,
    required this.onTap,
  });
  final String title, arabic, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          decoration: ScreenTint.cardDecoration(context),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(title, style: t.text.labelL.copyWith(color: c.ink)),
                    Text(
                      arabic,
                      textDirection: TextDirection.rtl,
                      style: t.text.arabicM.copyWith(
                        color: c.accent,
                        fontSize: 18,
                        height: 1.5,
                      ),
                    ),
                    Text(sub, style: t.text.caption.copyWith(color: c.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
