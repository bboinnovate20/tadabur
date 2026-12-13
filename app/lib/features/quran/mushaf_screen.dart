import 'dart:async';

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/motion.dart';
import '../../components/mushaf_frame.dart';
import '../../components/platform/app_loading.dart';
import '../../components/segmented_control.dart';
import '../../data/packs/pack_manifest.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../audio/mini_player.dart';
import '../audio/player_screen.dart';
import '../audio/quran_player.dart';
import '../audio/repeat_sheet.dart';
import '../goals/goal_session.dart';
import '../goals/goals.dart';
import '../home/routine_done.dart' show openedRoutineProvider;
import '../onboarding/onboarding_state.dart' show QuranGoalKind;
import 'bookmark_note.dart';
import 'reader_screen.dart';
import 'reading_settings.dart';
import 'reading_settings_sheet.dart';
import 'tajweed.dart';
import 'tajweed_sheets.dart';
import 'widgets/quran_widgets.dart';

/// The DigitalKhatt shaper (font loaded once, through FFI).
final dkShaperProvider = FutureProvider<DkShaper>((ref) => DkShaper.load());

/// Page geometry the engine was tuned on (DigitalKhatt/mushaf-android).
const _pageAspect = 1080 / 1700;

/// The mushaf page view (Figma 28–28e): DigitalKhatt's 1441 Madinah pages,
/// right to left like a printed mushaf. Tap the page for controls.
class MushafScreen extends ConsumerWidget {
  const MushafScreen({
    super.key,
    required this.page,
    this.goal = '',
    this.first = 1,
    this.last = mushafPageCount,
  });
  final int page;

  /// The goal this reading is for (opened from Home), or empty.
  final String goal;

  /// The pages that can be turned to: the whole mushaf, or a goal's portion.
  final int first, last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readingSettingsProvider);
    final p = ReaderPalette.of(settings.themeFor(Theme.of(context).brightness));
    return Scaffold(
      backgroundColor: p.bg,
      body: PackGate(
        packId: PackManifest.quranId,
        foreground: p.ink,
        ready: (_) => _Mushaf(
          initialPage: page.clamp(first, last),
          palette: p,
          goal: goal,
          first: first,
          last: last,
        ),
      ),
    );
  }
}

class _Mushaf extends ConsumerStatefulWidget {
  const _Mushaf({
    required this.initialPage,
    required this.palette,
    required this.goal,
    required this.first,
    required this.last,
  });
  final int initialPage, first, last;
  final String goal;
  final ReaderPalette palette;

  @override
  ConsumerState<_Mushaf> createState() => _MushafState();
}

class _MushafState extends ConsumerState<_Mushaf> {
  late final _pages = PageController(
    initialPage: widget.initialPage - widget.first,
  );
  late int _page = widget.initialPage;
  var _controls = false;
  var _exitPill = false;
  late final ReadingTracker _tracker;

  @override
  void initState() {
    super.initState();
    _tracker = ref.read(readingTrackerProvider)
      ..show(widget.initialPage, goal: widget.goal);
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyFullScreen());
  }

  @override
  void dispose() {
    _tracker.hide();
    _pages.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _applyFullScreen() {
    final full = ref.read(readingSettingsProvider).fullScreen;
    SystemChrome.setEnabledSystemUIMode(
      full ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  void _toggleFullScreen() {
    ref
        .read(readingSettingsProvider.notifier)
        .update((s) => s.copyWith(fullScreen: !s.fullScreen));
    setState(() => _controls = false);
    _applyFullScreen();
  }

  void _onTap() {
    final full = ref.read(readingSettingsProvider).fullScreen;
    if (full) {
      setState(() => _exitPill = true);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _exitPill = false);
      });
      return;
    }
    setState(() => _controls = !_controls);
  }

  Future<void> _savePosition(int page) async {
    final first = await ref.read(mushafFirstAyahProvider(page).future);
    if (first == null || !mounted) return;
    final a = await ref.read(ayahAtProvider(first).future);
    if (a != null && mounted) {
      await saveLastRead(ref.read(userDbProvider), a.ayahId);
    }
  }

  /// While reciting, turn to the page of the ayah being recited.
  Future<void> _follow(int surah, int ayah) async {
    final a = await ref.read(ayahAtProvider((surah, ayah)).future);
    if (a == null || !mounted) return;
    final spans = await ref.read(mushafAyahSpansProvider(_page).future);
    if (spans.any((l) => l.any((x) => x.surah == surah && x.ayah == ayah))) {
      return; // already on screen
    }
    final page = await ref.read(mushafPageOfProvider(a.ayahId).future);
    if (page == null || !mounted || !_pages.hasClients) return;
    if (page < widget.first || page > widget.last) return;
    await _pages.animateToPage(
      page - widget.first,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final settings = ref.watch(readingSettingsProvider);
    ref.listen(
      quranPlayerProvider.select(
        (s) => s == null || !s.follow ? null : (s.surah, s.ayah),
      ),
      (prev, next) {
        if (next != null && next != prev) _follow(next.$1, next.$2);
      },
    );
    return Stack(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onTap,
          child: PageView.builder(
            controller: _pages,
            // Right is the beginning, like a printed mushaf.
            reverse: true,
            itemCount: widget.last - widget.first + 1,
            onPageChanged: (i) {
              final page = widget.first + i;
              HapticFeedback.selectionClick();
              setState(() => _page = page);
              _tracker.show(page, goal: widget.goal);
              // Goal reading keeps its own place, apart from normal reading.
              if (widget.goal.isEmpty) _savePosition(page);
            },
            // Each page is clipped to its own bounds: the frame runs past
            // the screen edges and must not spill onto the next page mid-swipe.
            itemBuilder: (_, i) => ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Page(
                    page: widget.first + i,
                    palette: p,
                    tajweed: settings.tajweed,
                    onPlainTap: _onTap,
                  ),
                  _PageRibbon(page: widget.first + i, color: p.gold),
                ],
              ),
            ),
          ),
        ),
        if (!settings.fullScreen) ...[
          _Fade(
            visible: _controls,
            alignment: Alignment.topCenter,
            child: _TopControls(
              page: _page,
              palette: p,
              onFullScreen: _toggleFullScreen,
            ),
          ),
          _Fade(
            visible: _controls,
            alignment: Alignment.bottomCenter,
            child: _BottomControls(
              page: _page,
              palette: p,
              first: widget.first,
              last: widget.last,
              onJump: (n) => _pages.jumpToPage(n - widget.first),
            ),
          ),
        ],
        // While recitation is loaded the mini player stays reachable, in
        // full screen too, so it can always be paused.
        if (!_controls || settings.fullScreen)
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 16,
            child: const Center(child: MiniPlayer()),
          ),
        if (settings.fullScreen && _exitPill)
          Positioned(
            top: MediaQuery.viewPaddingOf(context).top + 16,
            left: 0,
            right: 0,
            child: Center(
              child: ActionChip(
                label: Text(AppLocalizations.of(context).mushafExitFullScreen),
                onPressed: _toggleFullScreen,
              ),
            ),
          ),
        if (!ref.watch(mushafHintClosedProvider))
          Positioned.fill(
            child: GestureTutorial(
              swipe: true,
              label: AppLocalizations.of(context).mushafTutorial,
              onClose: () =>
                  ref.read(mushafHintClosedProvider.notifier).close(),
            ),
          ),
      ],
    );
  }
}

class _Fade extends StatelessWidget {
  const _Fade({
    required this.visible,
    required this.alignment,
    required this.child,
  });
  final bool visible;
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        curve: easeOutStrong,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : Offset(0, alignment.y * 0.15),
          duration: const Duration(milliseconds: 220),
          curve: easeOutStrong,
          child: child,
        ),
      ),
    ),
  );
}

/// One page: surah and juz header, the 15 lines (8 on pages 1 and 2, centred)
/// and the page number.
/// The ribbon hanging over the top of the page it was placed on.
class _PageRibbon extends ConsumerWidget {
  const _PageRibbon({required this.page, required this.color});
  final int page;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(ribbonProvider).value?.page != page) {
      return const SizedBox.shrink();
    }
    return PositionedDirectional(
      top: 0,
      end: 36,
      child: RibbonMark(
        color: color,
        width: 12,
        height: MediaQuery.viewPaddingOf(context).top + 44,
      ),
    );
  }
}

class _Page extends ConsumerWidget {
  const _Page({
    required this.page,
    required this.palette,
    required this.tajweed,
    required this.onPlainTap,
  });
  final int page;
  final ReaderPalette palette;
  final bool tajweed;

  /// A tap that isn't on a tajweed colour (shows or hides the controls).
  final VoidCallback onPlainTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final p = palette;
    final lines = ref.watch(mushafLinesProvider(page)).value;
    final shaper = ref.watch(dkShaperProvider).value;
    final top = ref.watch(mushafTopAyahProvider(page)).value;
    final surahs = ref.watch(surahsProvider).value;
    final frame = ref.watch(mushafFrameImageProvider).value;
    final spans = ref.watch(mushafAyahSpansProvider(page)).value;
    final playing = ref.watch(
      quranPlayerProvider.select(
        (s) => s == null || !s.follow ? null : (s.surah, s.ayah),
      ),
    );
    final header = t.text.arabicM.copyWith(
      color: p.muted,
      fontSize: 18,
      height: 1.4,
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          children: [
            // Until the frame is loaded; then they sit in its cartouches.
            if (frame == null)
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Text(
                    top == null || surahs == null
                        ? ''
                        : 'سورة ${surahs[top.surah - 1].nameAr}',
                    textDirection: TextDirection.rtl,
                    style: header,
                  ),
                  const Spacer(),
                  Text(
                    top == null ? '' : 'الجزء ${arabicDigits(top.juz)}',
                    textDirection: TextDirection.rtl,
                    style: header,
                  ),
                ],
              ),
            Expanded(
              // Room above and below for the frame's border.
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 34),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: _pageAspect,
                    // The illuminated frame is painted around the page box, so
                    // the text keeps its size and position; at the sides it runs
                    // to the screen edges and is clipped there.
                    child: CustomPaint(
                      painter: frame == null
                          ? null
                          : MushafFramePainter(
                              image: frame,
                              title: top == null || surahs == null
                                  ? ''
                                  : 'سورة ${surahs[top.surah - 1].nameAr}',
                              subtitle: top == null
                                  ? ''
                                  : 'الجزء ${arabicDigits(top.juz)}',
                              pageNumber: arabicDigits(page),
                            ),
                      child: lines == null || shaper == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              container: true,
                              image: true,
                              label: AppLocalizations.of(context)
                                  .quranPageN(page),
                              child: LayoutBuilder(
                                builder: (context, box) => GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  // A tap on a coloured letter opens its rule;
                                  // any other tap is the page's own.
                                  onTapUp: (d) {
                                    final rule = tajweed
                                        ? _ruleAt(
                                            box.biggest,
                                            shaper,
                                            lines,
                                            d.localPosition,
                                          )
                                        : null;
                                    if (rule == null) {
                                      onPlainTap();
                                    } else {
                                      showTajweedRules(context, [rule]);
                                    }
                                  },
                                  child: CustomPaint(
                                    size: box.biggest,
                                    painter: _CentredPagePainter(
                                      shaper: shaper,
                                      lines: lines,
                                      tajweed: tajweed,
                                      ink: p.ink,
                                      theme: ref
                                          .watch(readingSettingsProvider)
                                          .themeFor(
                                            Theme.of(context).brightness,
                                          ),
                                      spans: spans,
                                      playing: playing,
                                      highlight: p.accent.withValues(
                                        alpha: 0.18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            if (frame == null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.gold),
                ),
                child: Text(
                  arabicDigits(page),
                  style: header.copyWith(color: p.ink),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Draws a page's lines; short pages (1 and 2) are spaced out and centred.
/// The tajweed rule of the letter at [point] on a page drawn by
/// [_CentredPagePainter] at [size] (same geometry, pages 1 and 2 included).
TajweedRule? _ruleAt(
  Size size,
  DkShaper shaper,
  List<String> lines,
  Offset point,
) {
  int? rgb;
  if (lines.length >= 15) {
    rgb = mushafColourAt(size, shaper, lines, point);
  } else {
    const spread = 1.4;
    final tall = size.height * spread;
    final block = tall * lines.length / 15;
    rgb = mushafColourAt(
      Size(size.width, tall),
      shaper,
      lines,
      point - Offset(0, (size.height - block) / 2),
      centreAll: true,
    );
  }
  return rgb == null ? null : TajweedRule.ofDigitalKhatt(rgb);
}

class _CentredPagePainter extends CustomPainter {
  _CentredPagePainter({
    required this.shaper,
    required this.lines,
    required this.tajweed,
    required this.ink,
    required this.theme,
    this.spans,
    this.playing,
    this.highlight = const Color(0x332E7D5B),
  });

  final DkShaper shaper;
  final List<String> lines;
  final bool tajweed;
  final Color ink;

  /// Rules are painted in the key's colours for this theme.
  final ReaderTheme theme;

  Color? _colourOf(int rgb) => TajweedRule.ofDigitalKhatt(rgb)?.colour(theme);

  /// The page's ayah spans and the ayah being recited (surah, ayah).
  final List<List<AyahSpan>>? spans;
  final (int, int)? playing;
  final Color highlight;

  bool Function(int, int)? get _highlighted {
    final sp = spans, on = playing;
    if (sp == null || on == null) return null;
    if (!sp.any((l) => l.any((a) => a.surah == on.$1 && a.ayah == on.$2))) {
      return null;
    }
    return (line, cluster) =>
        line < sp.length &&
        sp[line].any(
          (a) =>
              a.surah == on.$1 &&
              a.ayah == on.$2 &&
              cluster >= a.start &&
              cluster < a.end,
        );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (lines.length >= 15) {
      paintMushafPage(
        canvas,
        size,
        shaper,
        lines,
        tajweed: tajweed,
        ink: ink,
        colourOf: _colourOf,
        highlighted: _highlighted,
        highlight: highlight,
      );
      return;
    }
    // Pages 1 and 2 (8 lines) are set more openly in the printed mushaf:
    // lines 1.4x apart and centred, the block centred on the page. Letter size only
    // depends on the width, so it stays the same as on other pages.
    const spread = 1.4;
    final tall = size.height * spread;
    final block = tall * lines.length / 15;
    canvas.save();
    canvas.translate(0, (size.height - block) / 2);
    paintMushafPage(
      canvas,
      Size(size.width, tall),
      shaper,
      lines,
      tajweed: tajweed,
      ink: ink,
      colourOf: _colourOf,
      centreAll: true,
      highlighted: _highlighted,
      highlight: highlight,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CentredPagePainter old) =>
      !identical(old.lines, lines) ||
      old.theme != theme ||
      !identical(old.spans, spans) ||
      old.playing != playing ||
      old.highlight != highlight ||
      old.tajweed != tajweed ||
      old.ink != ink ||
      old.shaper != shaper;
}

class _TopControls extends ConsumerWidget {
  const _TopControls({
    required this.page,
    required this.palette,
    required this.onFullScreen,
  });
  final int page;
  final ReaderPalette palette;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final p = palette;
    final l = AppLocalizations.of(context);
    final settings = ref.watch(readingSettingsProvider);
    final top = ref.watch(mushafTopAyahProvider(page)).value;
    final surahs = ref.watch(surahsProvider).value;
    final saved = ref.watch(pageBookmarkedProvider(page)).value ?? false;
    final ribbonHere = ref.watch(ribbonProvider).value?.page == page;
    final name = top == null || surahs == null
        ? ''
        : surahs[top.surah - 1].nameTranslit;
    return Material(
      color: p.surface,
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.viewPaddingOf(context).top + 4,
          16,
          10,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Row(
              spacing: 8,
              children: [
                RoundIconButton(
                  icon: Icons.chevron_left_rounded,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  background: p.bg,
                  foreground: p.ink,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/quran'),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.text.labelL.copyWith(color: p.ink),
                      ),
                      Text(
                        top == null ? '' : l.mushafPageJuz(page, top.juz),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.text.caption.copyWith(
                          color: p.muted,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                RoundIconButton(
                  icon: saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  label: l.mushafBookmarkPage,
                  background: p.bg,
                  foreground: saved ? p.accent : p.ink,
                  onPressed: () => toggleBookmarkWithNote(
                    context,
                    ref,
                    () => togglePageBookmark(ref.read(userDbProvider), page),
                  ),
                ),
                RoundIconButton(
                  icon: Icons.bookmark_border_rounded,
                  label: ribbonHere ? l.ribbonRemove : l.ribbonPlace,
                  background: p.bg,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    final db = ref.read(userDbProvider);
                    ribbonHere ? removeRibbon(db) : placeRibbon(db, page: page);
                  },
                  child: AppIcon.ribbon(
                    on: ribbonHere,
                    color: ribbonHere ? p.gold : p.ink,
                    size: 20,
                  ),
                ),
                RoundIconButton(
                  icon: Icons.text_fields_rounded,
                  label: l.readerSettingsButton,
                  background: p.bg,
                  onPressed: top == null
                      ? null
                      : () async {
                          final ayat = await ref.read(
                            surahAyatProvider(top.surah).future,
                          );
                          if (context.mounted) {
                            await showReadingSettings(
                              context,
                              preview: ayat[top.ayah - 1],
                            );
                          }
                        },
                  child: Text(
                    'Aa',
                    style: t.text.labelL.copyWith(color: p.ink),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(
                  width: 116,
                  child: SegmentedControl<ReaderView>(
                    compact: true,
                    segments: [
                      (value: ReaderView.page, label: l.mushafViewPage),
                      (value: ReaderView.ayah, label: l.mushafViewAyah),
                    ],
                    selected: ReaderView.page,
                    onChanged: (v) {
                      if (v != ReaderView.ayah || top == null) return;
                      ref
                          .read(readingSettingsProvider.notifier)
                          .update((s) => s.copyWith(view: ReaderView.ayah));
                      context.replace('/quran/${top.surah}/${top.ayah}');
                    },
                  ),
                ),
                // Scales down rather than clipping on very narrow screens.
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          Semantics(
                            toggled: settings.tajweed,
                            child: ActionChip(
                              avatar: Icon(
                                Icons.palette_outlined,
                                size: 18,
                                color: settings.tajweed ? p.onaccent : p.ink,
                              ),
                              label: Text(l.mushafTajweed),
                              labelStyle: t.text.labelM.copyWith(
                                color: settings.tajweed ? p.onaccent : p.ink,
                              ),
                              backgroundColor: settings.tajweed
                                  ? p.accent
                                  : p.bg,
                              side: BorderSide.none,
                              shape: const StadiumBorder(),
                              onPressed: () => ref
                                  .read(readingSettingsProvider.notifier)
                                  .update(
                                    (s) => s.copyWith(tajweed: !s.tajweed),
                                  ),
                            ),
                          ),
                          IconButton(
                            tooltip: l.mushafColourKey,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.info_outline_rounded,
                              color: p.ink,
                            ),
                            onPressed: () => showTajweedKey(
                              context,
                              caption: l.mushafPrinting,
                            ),
                          ),
                          IconButton(
                            tooltip: l.mushafFullScreen,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(Icons.fullscreen_rounded, color: p.ink),
                            onPressed: onFullScreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomControls extends ConsumerWidget {
  const _BottomControls({
    required this.page,
    required this.palette,
    required this.first,
    required this.last,
    required this.onJump,
  });
  final int page, first, last;
  final ReaderPalette palette;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final p = palette;
    final l = AppLocalizations.of(context);
    final top = ref.watch(mushafTopAyahProvider(page)).value;
    final opening = ref.watch(mushafFirstAyahProvider(page)).value;
    final surahs = ref.watch(surahsProvider).value;
    final light = p.brightness == Brightness.light;
    return Material(
      color: p.surface,
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.mushafPageOf(page, mushafPageCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.labelM.copyWith(
                      color: p.ink,
                      fontFeatures: tabular,
                    ),
                  ),
                ),
                if (top != null && surahs != null)
                  Flexible(
                    child: Text(
                      l.mushafSurahN(
                        top.surah,
                        surahs[top.surah - 1].nameTranslit,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.caption.copyWith(color: p.muted),
                    ),
                  ),
              ],
            ),
            // Right is the beginning, like a printed mushaf.
            if (last > first)
              Directionality(
                textDirection: TextDirection.rtl,
                child: Slider(
                  value: page.toDouble(),
                  min: first.toDouble(),
                  max: last.toDouble(),
                  activeColor: p.accent,
                  inactiveColor: p.line,
                  label: '$page',
                  onChanged: (v) => onJump(v.round()),
                ),
              ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Material(
                    color: light ? p.ink : p.accentsoft,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      // Starts at the first ayah on this page, as shown.
                      onTap: opening == null
                          ? null
                          : () => playAndOpen(
                              context,
                              ref,
                              opening.$1,
                              opening.$2,
                            ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          spacing: 12,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: p.accent,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: p.onaccent,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.mushafPlayPage(page),
                                    style: t.text.labelM.copyWith(
                                      color: light ? p.bg : p.ink,
                                    ),
                                  ),
                                  Text(
                                    ref.watch(reciterNameProvider),
                                    style: t.text.caption.copyWith(
                                      color: (light ? p.bg : p.ink).withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                RoundIconButton(
                  icon: Icons.repeat_rounded,
                  label: l.repeatTitle,
                  size: 56,
                  background: light ? p.ink : p.accentsoft,
                  foreground: light ? p.bg : p.ink,
                  onPressed: opening == null
                      ? null
                      : () => showRepeatSheet(
                          context,
                          surah: opening.$1,
                          ayah: opening.$2,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The reader route: ayah by ayah, or the mushaf page the ayah is on,
/// following the person's chosen view.
class QuranReaderRoute extends ConsumerWidget {
  const QuranReaderRoute({super.key, required this.surah, required this.ayah});
  final int surah, ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(readingSettingsProvider.select((s) => s.view));
    if (view == ReaderView.ayah) return ReaderScreen(surah: surah, ayah: ayah);
    if (ref.watch(quranDbProvider) == null) return const MushafScreen(page: 1);
    final a = ref.watch(ayahAtProvider((surah, ayah))).value;
    final page = a == null
        ? null
        : ref.watch(mushafPageOfProvider(a.ayahId)).value;
    if (page == null) {
      return const Scaffold(body: Center(child: AppLoading()));
    }
    return MushafScreen(key: ValueKey(page), page: page);
  }
}

/// The Quran goal's reader: opens at the goal's own place, in the person's
/// chosen view. Reading here counts for the goal.
class GoalReaderRoute extends ConsumerStatefulWidget {
  const GoalReaderRoute({super.key});

  @override
  ConsumerState<GoalReaderRoute> createState() => _GoalReaderRouteState();
}

class _GoalReaderRouteState extends ConsumerState<GoalReaderRoute> {
  /// In the ayah view: the surah being read, once moved on from the start.
  (int, int)? _at;

  /// Between the day's reading and the missed pages: the first reader closes
  /// before the next opens, so its time is written and counting starts anew.
  var _switching = false;

  Future<void> _readMissed() async {
    setState(() => _switching = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    ref.invalidate(quranPortionProvider);
    await ref.read(quranPortionProvider.future);
    if (!mounted) return;
    setState(() {
      _at = null;
      _switching = false;
    });
  }

  /// Past the portion, in normal reading: after its last page, or where the
  /// reading stopped for a goal in minutes.
  Future<void> _continue(QuranPortion portion) async {
    final g = ref.read(goalsProvider).value?[quranGoalKey];
    final byMinutes = g?.quranMeasure == QuranGoalKind.minutes;
    final page = byMinutes
        ? (g?.position ?? portion.first)
        : (portion.last + 1).clamp(1, mushafPageCount);
    final top = await ref.read(mushafTopAyahProvider(page).future);
    if (!mounted) return;
    unawaited(HapticFeedback.selectionClick());
    // The goal is met: no floating Done over normal reading.
    ref.read(openedRoutineProvider.notifier).clear();
    context.go(
      top == null ? '/quran/page/$page' : '/quran/${top.surah}/${top.ayah}',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read once: the goal's place moves while reading, and the reader must
    // not jump with it.
    final portion = ref.watch(quranPortionProvider).value;
    final view = ref.watch(readingSettingsProvider.select((s) => s.view));
    if (portion == null || _switching) {
      return const Scaffold(body: Center(child: AppLoading()));
    }
    final page = portion.first;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(firstReadingProvider.notifier).begun(),
    );
    // Goal reading follows the chosen view: the mushaf, or ayah by ayah with
    // the page ends marked.
    final Widget reader;
    if (view == ReaderView.page || ref.watch(quranDbProvider) == null) {
      reader = MushafScreen(
        page: page,
        goal: quranGoalKey,
        first: portion.first,
        last: portion.last,
      );
    } else {
      final top = ref.watch(mushafTopAyahProvider(page)).value;
      // The portion ends where the page after it begins.
      final after = portion.last < mushafPageCount
          ? ref.watch(mushafTopAyahProvider(portion.last + 1))
          : null;
      if (top == null && _at == null || after != null && after.isLoading) {
        return const Scaffold(body: Center(child: AppLoading()));
      }
      final end = after?.value;
      final (surah, ayah) = _at ?? (top!.surah, top.ayah);
      reader = ReaderScreen(
        key: ValueKey(surah),
        surah: surah,
        ayah: ayah,
        goal: quranGoalKey,
        end: end == null ? null : (end.surah, end.ayah),
        onNextSurah: () => setState(() => _at = (surah + 1, 1)),
      );
    }
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Column(
        children: [
          // Routine mode, at a glance, with the way back to normal reading.
          Container(
            color: _routineGreen,
            padding: EdgeInsets.fromLTRB(16, pad.top + 4, 4, 4),
            child: Row(
              spacing: 8,
              children: [
                const Icon(
                  Icons.event_repeat_rounded,
                  size: 18,
                  color: Colors.white,
                ),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).routineMode,
                    style: context.tokens.text.labelM.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => context.go('/quran'),
                  child: Text(AppLocalizations.of(context).routineNormalQuran),
                ),
              ],
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: reader,
            ),
          ),
          GoalSessionBar(
            onContinue: () => _continue(portion),
            catchUp: portion.missed == 0
                ? null
                : (
                    missed: portion.missed,
                    pages: portion.last - portion.first + 1,
                  ),
            onReadMissed: _readMissed,
          ),
        ],
      ),
    );
  }
}

/// Routine mode's strip: green, apart from the brand purple of normal reading;
/// white on it is 5:1.
const _routineGreen = Color(0xFF2E7D5B);
