import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart' show quranScrollProvider;
import '../../components/app_icon.dart';
import '../../components/motion.dart';
import '../../components/screen_tint.dart';
import '../../components/segmented_control.dart';
import '../../data/choices/choices.dart';
import '../../data/packs/pack_manifest.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/surah_fonts.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../audio/player_screen.dart';
import '../audio/quran_player.dart';
import '../home/home_screen.dart' show homeTabBarSpace;
import '../search/search_screen.dart';
import 'choice_sheet.dart';
import 'go_to_sheet.dart';
import 'reading_settings.dart' show readingSettingsProvider;
import 'widgets/quran_widgets.dart';

enum QuranList { surah, juz, pages }

final _quranListProvider = NotifierProvider<_ListNotifier, QuranList>(
  _ListNotifier.new,
);

class _ListNotifier extends Notifier<QuranList> {
  @override
  QuranList build() => QuranList.surah;
  void set(QuranList v) => state = v;
}

/// The Quran tab: continue reading, your reciter, and the surah, juz and page
/// lists. Downloads the Quran pack the first time it opens.
class QuranScreen extends ConsumerWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.viewPaddingOf(context);
    final header = Padding(
      padding: EdgeInsets.fromLTRB(
        t.space.gutter,
        pad.top + 12,
        t.space.gutter,
        0,
      ),
      child: Row(
        spacing: t.space.s,
        children: [
          Expanded(
            child: Text(
              l.quranTitle,
              style: t.text.displayL.copyWith(color: c.ink),
            ),
          ),
          RoundIconButton(
            icon: Icons.near_me_outlined,
            label: l.goToTitle,
            onPressed: ref.watch(quranDbProvider) == null
                ? null
                : () => showGoToSheet(context),
          ),
          RoundIconButton(
            icon: Icons.bookmark_border_rounded,
            label: l.quranBookmarks,
            onPressed: () => context.push('/quran/bookmarks'),
          ),
        ],
      ),
    );
    return ColoredBox(
      color: ScreenTint.bg(context),
      child: Stack(
        children: [
          Column(
            children: [
              header,
              Expanded(
                child: PackGate(
                  packId: PackManifest.quranId,
                  ready: (_) => const _QuranLists(),
                ),
              ),
            ],
          ),
          // Search sits just above the tab bar.
          Positioned(
            left: 16,
            right: 16,
            bottom:
                MediaQuery.viewPaddingOf(context).bottom + homeTabBarSpace - 12,
            child: const QuranSearchPill(),
          ),
        ],
      ),
    );
  }
}

class _QuranLists extends ConsumerWidget {
  const _QuranLists();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final list = ref.watch(_quranListProvider);
    final gutter = EdgeInsets.symmetric(horizontal: t.space.gutter);
    final bottom =
        MediaQuery.viewPaddingOf(context).bottom + homeTabBarSpace + 72;
    final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
    final Widget body = switch (list) {
      QuranList.surah => _SurahList(surahs: surahs),
      QuranList.juz => _JuzList(surahs: surahs),
      QuranList.pages => _PageGrid(surahs: surahs),
    };
    return CustomScrollView(
      controller: ref.watch(quranScrollProvider),
      slivers: [
        SliverPadding(
          padding: gutter.copyWith(top: 16, bottom: 16),
          sliver: const SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [_ContinueReading(), _RibbonCard(), _ReciterCard()],
            ),
          ),
        ),
        // Surah / Juz / Pages stays at the top while the list scrolls.
        PinnedHeaderSliver(
          child: ColoredBox(
            color: ScreenTint.bg(context),
            child: Padding(
              padding: gutter.copyWith(top: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  SegmentedControl<QuranList>(
                    segments: [
                      (value: QuranList.surah, label: l.quranSurah),
                      (value: QuranList.juz, label: l.quranJuz),
                      (value: QuranList.pages, label: l.quranPages),
                    ],
                    selected: list,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      ref.read(_quranListProvider.notifier).set(v);
                    },
                  ),
                  Text(switch (list) {
                    QuranList.surah => l.quranAllSurahs(surahs.length),
                    QuranList.juz => l.quranAllJuz(30),
                    QuranList.pages => l.quranPagesCount(604),
                  }, style: t.text.labelM.copyWith(color: c.ink)),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: gutter.copyWith(top: 8, bottom: bottom),
          sliver: body,
        ),
      ],
    );
  }
}

/// "Continue reading": where the person last read, with progress in the surah.
class _ContinueReading extends ConsumerWidget {
  const _ContinueReading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastReadProvider).value;
    if (last == null) return const SizedBox.shrink();
    final ayah = ref.watch(ayahByIdProvider(last)).value;
    final surahs = ref.watch(surahsProvider).value;
    if (ayah == null || surahs == null) return const SizedBox(height: 114);
    final s = surahs[ayah.surah - 1];
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final onHero = c.onhero;
    return PressScale(
      child: GestureDetector(
        onTap: () => context.push('/quran/${ayah.surah}/${ayah.ayah}'),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ScreenTint.edge(context)),
            gradient: LinearGradient(
              begin: const Alignment(-0.8, -1),
              end: const Alignment(0.8, 1),
              colors: [c.hero1, c.hero2],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      l.quranContinue.toUpperCase(),
                      style: t.text.overline.copyWith(
                        color: onHero.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      s.nameTranslit,
                      style: t.text.displayM.copyWith(color: onHero),
                    ),
                    Text(
                      l.quranAyahOf(ayah.ayah, s.ayahCount),
                      style: t.text.caption.copyWith(
                        color: onHero.withValues(alpha: 0.75),
                        fontFeatures: tabular,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: ayah.ayah / s.ayahCount,
                        minHeight: 4,
                        color: c.gold,
                        backgroundColor: onHero.withValues(alpha: 0.18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    surahNameText(s.surah),
                    semanticsLabel: s.nameAr,
                    style: TextStyle(
                      fontFamily: surahNameFont,
                      fontSize: 40,
                      height: 1.1,
                      color: c.gold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reciter, in one line: "Reciter · Mahmoud Khalil Al-Husary ›". Opens the
/// reciter list (one reciter in the pack for now).
/// Where the ribbon lies, in one line: "Ribbon · Al-Kahf · Page 293 ›".
/// Hidden until one is placed (mushaf top bar, or an ayah's options).
class _RibbonCard extends ConsumerWidget {
  const _RibbonCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ribbon = ref.watch(ribbonProvider).value;
    if (ribbon == null) return const SizedBox.shrink();
    final page = ribbon.page;
    final ayah = page != null
        ? ref.watch(mushafTopAyahProvider(page)).value
        : ref.watch(ayahByIdProvider(ribbon.ayahId!)).value;
    final surahs = ref.watch(surahsProvider).value;
    if (ayah == null || surahs == null) return const SizedBox.shrink();
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final where = page != null
        ? l.ribbonPage(surahs[ayah.surah - 1].nameTranslit, page)
        : l.ribbonAyah(surahs[ayah.surah - 1].nameTranslit, ayah.ayah);
    return PressScale(
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: ScreenTint.cardDecoration(context),
          child: InkWell(
            borderRadius: BorderRadius.circular(t.radius.card),
            onTap: () => context.push(
              page != null
                  ? '/quran/page/$page'
                  : '/quran/${ayah.surah}/${ayah.ayah}',
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                spacing: 10,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.goldsoft,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon.ribbon(on: true, size: 17, color: c.goldink),
                  ),
                  Text(
                    l.ribbonTitle,
                    style: t.text.labelM.copyWith(color: c.muted),
                  ),
                  Text('·', style: t.text.labelM.copyWith(color: c.muted)),
                  Expanded(
                    child: Text(
                      where,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReciterCard extends ConsumerWidget {
  const _ReciterCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return PressScale(
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: ScreenTint.cardDecoration(context),
          child: InkWell(
            borderRadius: BorderRadius.circular(t.radius.card),
            onTap: () => _showReciters(context, ref),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                spacing: 10,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c.goldsoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mic_none_rounded,
                      size: 17,
                      color: c.goldink,
                    ),
                  ),
                  Text(
                    l.quranReciter,
                    style: t.text.labelM.copyWith(color: c.muted),
                  ),
                  Text('·', style: t.text.labelM.copyWith(color: c.muted)),
                  Expanded(
                    child: Text(
                      ref.watch(reciterNameProvider),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The reciters to choose from (Quranic Universal Library adds seven).
Future<void> _showReciters(BuildContext context, WidgetRef ref) {
  final s = ref.read(readingSettingsProvider);
  return showChoiceSheet(
    context,
    title: AppLocalizations.of(context).quranReciter,
    choices: reciterChoices,
    selected: s.reciter,
    packOf: reciterPack,
    onPick: (id) => ref
        .read(readingSettingsProvider.notifier)
        .update((x) => x.copyWith(reciter: id)),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final int number;
  final String title, subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: ScreenTint.line(context))),
        ),
        child: Row(
          spacing: 12,
          children: [
            NumberBadge(number: number),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: t.text.labelL.copyWith(color: c.ink)),
                  Text(
                    subtitle,
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _SurahList extends ConsumerWidget {
  const _SurahList({required this.surahs});
  final List<SurahData> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return SliverList.builder(
      itemCount: surahs.length,
      itemBuilder: (context, i) {
        final s = surahs[i];
        return _Row(
          number: s.surah,
          title: s.nameTranslit,
          subtitle: s.nameEn,
          onTap: () => context.push('/quran/${s.surah}/1'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        surahNameText(s.surah),
                        semanticsLabel: s.nameAr,
                        style: TextStyle(
                          fontFamily: surahNameFont,
                          fontSize: 30,
                          height: 1.2,
                          color: c.accent,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    l.quranAyahCount(s.ayahCount),
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
                ],
              ),
              RoundIconButton(
                icon: Icons.play_arrow_rounded,
                label: '${l.readerPlay} ${s.nameTranslit}',
                background: c.accentsoft,
                foreground: c.accent,
                onPressed: () => playAndOpen(context, ref, s.surah, 1),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _JuzList extends ConsumerWidget {
  const _JuzList({required this.surahs});
  final List<SurahData> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final starts = ref.watch(juzStartsProvider).value ?? const <AyahData>[];
    return SliverList.builder(
      itemCount: starts.length,
      itemBuilder: (context, i) {
        final a = starts[i];
        final name = surahs.isEmpty ? '' : surahs[a.surah - 1].nameTranslit;
        return _Row(
          number: a.juz,
          title: l.quranJuzN(a.juz),
          subtitle: l.quranStarts(name, '${a.surah}:${a.ayah}', a.page),
          onTap: () => context.push('/quran/${a.surah}/${a.ayah}'),
        );
      },
    );
  }
}

class _PageGrid extends ConsumerStatefulWidget {
  const _PageGrid({required this.surahs});
  final List<SurahData> surahs;

  @override
  ConsumerState<_PageGrid> createState() => _PageGridState();
}

class _PageGridState extends ConsumerState<_PageGrid> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _open(List<AyahData> starts, int page) {
    if (page < 1 || page > starts.length) return;
    final a = starts[page - 1];
    context.push('/quran/${a.surah}/${a.ayah}');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final starts = ref.watch(pageStartsProvider).value ?? const <AyahData>[];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
            decoration: ScreenTint.cardDecoration(context),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _field,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.go,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSubmitted: (v) => _open(starts, int.tryParse(v) ?? 0),
                    decoration: InputDecoration.collapsed(
                      hintText: l.quranGoToPage,
                      hintStyle: t.text.bodyM.copyWith(color: c.muted),
                    ),
                    style: t.text.bodyM.copyWith(color: c.ink),
                  ),
                ),
                FilledButton(
                  onPressed: () =>
                      _open(starts, int.tryParse(_field.text) ?? 0),
                  child: Text(l.quranGo),
                ),
              ],
            ),
          ),
        ),
        SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemCount: starts.length,
          itemBuilder: (context, i) {
            final a = starts[i];
            final name = widget.surahs.isEmpty
                ? ''
                : widget.surahs[a.surah - 1].nameTranslit;
            return PressScale(
              child: GestureDetector(
                onTap: () => _open(starts, i + 1),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: ScreenTint.cardDecoration(context, radius: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var k = 0; k < 6; k++)
                        Container(
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: ScreenTint.line(context),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        '${a.page}',
                        style: t.text.labelL.copyWith(
                          color: c.ink,
                          fontFeatures: tabular,
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.text.caption.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
