import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/cookie_button.dart';
import '../../components/platform/app_loading.dart';
import '../../data/choices/choices.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/tafsir/tafsir_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import 'choice_sheet.dart';
import 'reader_screen.dart' show AyahBody;
import 'reading_settings.dart';
import 'tafsir_text.dart';
import 'widgets/quran_widgets.dart' show PackGate;

/// Tafsir Ibn Kathir in Arabic, Dar Tayba edition (ed. al-Salamah, 2nd ed.
/// 1420 AH), on Shamela.
final shamelaIbnKathir = Uri.parse('https://shamela.ws/book/8473');

/// "18:9–12" for a passage, "18:10" for a single ayah.
String passageRange(AyahData first, AyahData last) =>
    first.ayahId == last.ayahId
    ? '${first.surah}:${first.ayah}'
    : first.surah == last.surah
    ? '${first.surah}:${first.ayah}–${last.ayah}'
    : '${first.surah}:${first.ayah}–${last.surah}:${last.ayah}';

/// Tafsir and notes for one ayah (Figma 20e), laid out for reading: a top
/// bar that stays while scrolling, the ayah and its meaning, Tafsir Ibn
/// Kathir as running text from this ayah's part (the whole passage a tap
/// away), key points, and the person's reflection behind a floating note
/// button. Select any sentence of the tafsir to keep it as a key point.
class TafsirScreen extends ConsumerStatefulWidget {
  const TafsirScreen({
    super.key,
    required this.surah,
    required this.ayah,
    this.focusReflection = false,
  });

  final int surah, ayah;

  /// Opened from "Reflect": the reflection opens at once.
  final bool focusReflection;

  @override
  ConsumerState<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends ConsumerState<TafsirScreen> {
  var _opened = false;

  Future<void> _reflect(int ayahId) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.tokens.color.bg,
    builder: (context) => _ReflectionSheet(ayahId: ayahId),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value;
    final ayat = ref.watch(surahAyatProvider(widget.surah)).value;
    final pad = MediaQuery.viewPaddingOf(context);
    if (surahs == null || ayat == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: const Center(child: AppLoading()),
      );
    }
    final row = ayat[(widget.ayah.clamp(1, ayat.length)) - 1];
    if (widget.focusReflection && !_opened) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reflect(row.a.ayahId);
      });
    }
    final palette = ReaderPalette.app(context);
    return Scaffold(
      backgroundColor: c.bg,
      floatingActionButton: CookieButton(
        tooltip: l.tafsirMyReflection,
        onTap: () => _reflect(row.a.ayahId),
        child: Icon(Icons.edit_note_rounded, size: 32, color: c.onaccent),
      ),
      body: CustomScrollView(
        slivers: [
          // Stays at the top while reading.
          SliverAppBar(
            pinned: true,
            backgroundColor: c.bg,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 2,
            shadowColor: c.ink.withValues(alpha: 0.12),
            toolbarHeight: 64,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icon(Icons.chevron_left_rounded, color: c.ink, size: 30),
              onPressed: () => context.pop(),
            ),
            centerTitle: true,
            title: Column(
              children: [
                Text(
                  surahs[widget.surah - 1].nameTranslit,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                Text(
                  '${l.goToAyah} ${row.a.ayah}',
                  style: t.text.caption.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, pad.bottom + 120),
            sliver: SliverList.list(
              children: [
                _overline(context, l.tafsirMeaning),
                const SizedBox(height: 12),
                AyahBody(
                  row: row,
                  palette: palette,
                  settings: ref
                      .watch(readingSettingsProvider)
                      .copyWith(showTranslation: true),
                ),
                const SizedBox(height: 28),
                Divider(height: 1, color: c.line),
                const SizedBox(height: 28),
                PackGate(
                  packId: ref.watch(tafsirIdProvider),
                  ready: (_) => _TafsirSections(
                    row: row,
                    onReflect: () => _reflect(row.a.ayahId),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _overline(BuildContext context, String s) => Text(
  s.toUpperCase(),
  style: context.tokens.text.overline.copyWith(
    color: context.tokens.color.muted,
  ),
);

/// Reading sizes for tafsir text: larger than the app's body text.
TextStyle _paragraph(BuildContext context) => context.tokens.text.bodyL
    .copyWith(color: context.tokens.color.ink, fontSize: 18, height: 1.65);

class _TafsirSections extends ConsumerStatefulWidget {
  const _TafsirSections({required this.row, required this.onReflect});
  final AyatOfSurahResult row;
  final VoidCallback onReflect;

  @override
  ConsumerState<_TafsirSections> createState() => _TafsirSectionsState();
}

class _TafsirSectionsState extends ConsumerState<_TafsirSections> {
  /// The whole passage, not only this ayah's part.
  var _whole = false;
  String _selected = '';

  Future<void> _addKeyPoint(TafsirData passage) async {
    final quote = _selected.trim();
    if (quote.isEmpty) return;
    unawaited(HapticFeedback.selectionClick());
    await addKeyPoint(
      ref.read(userDbProvider),
      tafsirId: ref.read(tafsirIdProvider),
      startAyahId: passage.startAyahId,
      endAyahId: passage.endAyahId,
      quote: quote,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).readerSaved),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final row = widget.row;
    final passage = ref.watch(tafsirPassageProvider(row.a.ayahId)).value;
    if (passage == null) return const SizedBox(height: 120);
    final first = ref.watch(ayahByIdProvider(passage.startAyahId)).value;
    final last = ref.watch(ayahByIdProvider(passage.endAyahId)).value;
    final choice = choiceOf(tafsirChoices, ref.watch(tafsirIdProvider));
    final range = first == null || last == null
        ? ''
        : passageRange(first, last);
    final blocks = parseTafsir(passage.textHtml);
    final anchor = anchorFor(blocks, row.a.textUthmani) ?? 0;
    final shown = _whole ? blocks : blocks.skip(anchor).toList();
    final points =
        ref
            .watch(
              keyPointsProvider((
                ref.watch(tafsirIdProvider),
                passage.startAyahId,
              )),
            )
            .value ??
        const [];
    final reflection = ref.watch(reflectionProvider(row.a.ayahId)).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The tafsir's name opens the list of tafsirs.
        Row(
          children: [
            Expanded(
              child: _overline(context, l.tafsirHeading(choice.name, range)),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: Text(l.tafsirChange),
              onPressed: () => showChoiceSheet(
                context,
                title: l.readerTafsirPick,
                choices: tafsirChoices,
                selected: choice.id,
                packOf: (id) => id,
                onPick: (id) => ref
                    .read(readingSettingsProvider.notifier)
                    .update((x) => x.copyWith(tafsir: id)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (anchor > 0 && !_whole)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              icon: const Icon(Icons.vertical_align_top_rounded, size: 18),
              label: Text(l.tafsirWholePassage),
              onPressed: () => setState(() => _whole = true),
            ),
          ),
        SelectionArea(
          onSelectionChanged: (content) => _selected = content?.plainText ?? '',
          contextMenuBuilder: (context, state) =>
              AdaptiveTextSelectionToolbar.buttonItems(
                anchors: state.contextMenuAnchors,
                buttonItems: [
                  ContextMenuButtonItem(
                    label: l.tafsirAddKeyPoint,
                    onPressed: () {
                      ContextMenuController.removeAny();
                      _addKeyPoint(passage);
                    },
                  ),
                  ...state.contextMenuButtonItems,
                ],
              ),
          child: TafsirBlocks(blocks: shown),
        ),
        const SizedBox(height: 8),
        Text(choice.credit, style: t.text.caption.copyWith(color: c.muted)),
        if (choice.id == 'ibn-kathir-en' || choice.id == 'ibn-kathir-ar')
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: Text(l.tafsirShamela),
              // The Arabic original (Dar Tayba ed.): opened on shamela.ws,
              // nothing from it is copied into the app.
              onPressed: () => launchUrl(
                shamelaIbnKathir,
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
        if (points.isNotEmpty) ...[
          const SizedBox(height: 24),
          _overline(context, l.tafsirKeyPoints),
          const SizedBox(height: 12),
          for (final k in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Dismissible(
                key: ValueKey(k.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    l.tafsirRemove,
                    style: t.text.labelM.copyWith(color: c.muted),
                  ),
                ),
                onDismissed: (_) =>
                    deleteKeyPoint(ref.read(userDbProvider), k.id),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: c.gold,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text('“${k.quote}”', style: _paragraph(context)),
                            Text(
                              l.tafsirKeyPointSource(choice.name, range),
                              style: t.text.caption.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
        if (reflection != null && reflection.body.trim().isNotEmpty) ...[
          const SizedBox(height: 24),
          _overline(context, l.tafsirMyReflection),
          const SizedBox(height: 10),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: widget.onReflect,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(reflection.body, style: _paragraph(context)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Tafsir text for reading: headings, paragraphs at reading size, and the
/// Arabic it quotes, large and with room between lines.
class TafsirBlocks extends StatelessWidget {
  const TafsirBlocks({super.key, required this.blocks});
  final List<TafsirBlock> blocks;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in blocks)
          Padding(
            padding: EdgeInsets.only(
              top: b.kind == TafsirBlockKind.heading ? 10 : 0,
              bottom: 16,
            ),
            child: switch (b.kind) {
              TafsirBlockKind.heading => Text(
                b.text,
                style: t.text.labelL.copyWith(
                  color: c.ink,
                  fontSize: 19,
                  height: 1.4,
                ),
              ),
              TafsirBlockKind.arabic => Text(
                b.text,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: t.text.arabicM.copyWith(
                  color: c.ink,
                  fontSize: 26,
                  height: 2.0,
                ),
              ),
              TafsirBlockKind.paragraph => Text(
                b.text,
                style: _paragraph(context),
              ),
            },
          ),
      ],
    );
  }
}

/// The reflection, written in a sheet over the tafsir.
class _ReflectionSheet extends StatelessWidget {
  const _ReflectionSheet({required this.ayahId});
  final int ayahId;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.tafsirMyReflection,
                  style: t.text.displayM.copyWith(color: c.ink),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.homeRoutineDone),
              ),
            ],
          ),
          _ReflectionField(ayahId: ayahId, autofocus: true),
        ],
      ),
    );
  }
}

/// The person's reflection on the ayah, saved as they type.
class _ReflectionField extends ConsumerStatefulWidget {
  const _ReflectionField({required this.ayahId, required this.autofocus});
  final int ayahId;
  final bool autofocus;

  @override
  ConsumerState<_ReflectionField> createState() => _ReflectionFieldState();
}

class _ReflectionFieldState extends ConsumerState<_ReflectionField> {
  final _text = TextEditingController();
  late final UserDb _db = ref.read(userDbProvider);
  Timer? _save;
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    _db; // read while ref is usable; dispose saves through it.
  }

  @override
  void dispose() {
    _save?.cancel();
    if (_loaded) saveReflection(_db, widget.ayahId, _text.text);
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final saved = ref.watch(reflectionProvider(widget.ayahId));
    if (!_loaded && saved.hasValue) {
      _loaded = true;
      _text.text = saved.value?.body ?? '';
    }
    return TextField(
      controller: _text,
      autofocus: widget.autofocus,
      minLines: 6,
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (v) {
        _save?.cancel();
        _save = Timer(
          const Duration(milliseconds: 600),
          () => saveReflection(_db, widget.ayahId, v),
        );
      },
      style: t.text.bodyL.copyWith(color: c.ink, fontSize: 18, height: 1.6),
      decoration: InputDecoration(
        hintText: l.tafsirWriteReflection,
        hintStyle: t.text.bodyM.copyWith(color: c.muted),
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.line),
        ),
      ),
    );
  }
}
