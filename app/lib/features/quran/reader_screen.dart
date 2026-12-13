import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/platform/app_loading.dart';
import '../../data/choices/choices.dart';
import '../../data/packs/pack_manifest.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/surah_fonts.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../audio/mini_player.dart';
import '../audio/player_screen.dart';
import '../audio/quran_player.dart';
import '../audio/repeat_sheet.dart';
import '../badges/badges.dart' show BadgeId, badgesProvider;
import '../goals/goals.dart';
import 'ayah_options.dart';
import 'dk_ayah_text.dart';
import 'mushaf_screen.dart' show dkShaperProvider;
import 'quran_display.dart';
import 'reading_settings.dart';
import 'reading_settings_sheet.dart';
import 'tajweed.dart';
import 'tajweed_sheets.dart';
import 'tajweed_text.dart';
import 'widgets/quran_widgets.dart';

/// The ayah-by-ayah reader for one surah, opened at [ayah]. Long-press an
/// ayah for options. Saves the reading position as the person scrolls.
class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({
    super.key,
    required this.surah,
    required this.ayah,
    this.goal = '',
    this.onNextSurah,
    this.end,
  });

  final int surah, ayah;

  /// The goal this reading is for (opened from Home), or empty.
  final String goal;

  /// A goal's portion: shown from [ayah], stopping before this ayah
  /// (surah, ayah). Null: the whole surah.
  final (int, int)? end;

  /// Pulled past the end of the surah: open the next one. Null: the reader
  /// opens it by route.
  final VoidCallback? onNextSurah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readingSettingsProvider);
    final p = ReaderPalette.of(settings.themeFor(Theme.of(context).brightness));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: p.bg,
        body: PackGate(
          packId: PackManifest.quranId,
          foreground: p.ink,
          ready: (_) => _Reader(
            surah: surah,
            ayah: ayah,
            palette: p,
            goal: goal,
            onNextSurah: onNextSurah,
            end: end,
          ),
        ),
      ),
    );
  }
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({
    required this.surah,
    required this.ayah,
    required this.palette,
    required this.goal,
    this.onNextSurah,
    this.end,
  });

  final VoidCallback? onNextSurah;
  final (int, int)? end;
  final int surah, ayah;
  final String goal;
  final ReaderPalette palette;

  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> {
  final _centre = UniqueKey();
  final _keys = <int, GlobalKey>{};
  final _scroll = ScrollController();
  final _listKey = GlobalKey();
  int? _topAyah;
  var _savedOpening = false;

  /// Pages already counted as scrolled past in this sitting.
  final _passed = <int>{};

  /// How far past the end of the surah it is pulled (0–1 of the way to
  /// opening the next one).
  final _pull = ValueNotifier<double>(0);
  var _leaving = false;
  static const _pullToOpen = 110.0;
  late final ReadingTracker _tracker;

  @override
  void initState() {
    super.initState();
    _topAyah = widget.ayah;
    _tracker = ref.read(readingTrackerProvider);
  }

  @override
  void dispose() {
    _tracker.hide();
    _pull.dispose();
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(int ayah) => _keys.putIfAbsent(ayah, GlobalKey.new);

  /// The first ayah whose bottom is inside the list (below the top bar).
  int? _visibleTop() {
    final list = _listKey.currentContext?.findRenderObject() as RenderBox?;
    // Not laid out yet (e.g. mid page transition): fall back to the last known.
    if (list == null || !list.hasSize) return null;
    final top = list.localToGlobal(Offset.zero).dy;
    int? best;
    for (final MapEntry(:key, value: gk) in _keys.entries) {
      final box = gk.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y + box.size.height > top + 1 && (best == null || key < best)) {
        best = key;
      }
    }
    return best;
  }

  /// The last ayah seen to its end: its bottom is above the list's bottom.
  int? _visibleEnd() {
    final list = _listKey.currentContext?.findRenderObject() as RenderBox?;
    if (list == null || !list.hasSize) return null;
    final bottom = list.localToGlobal(Offset.zero).dy + list.size.height;
    int? best;
    for (final MapEntry(:key, value: gk) in _keys.entries) {
      final box = gk.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y + box.size.height <= bottom + 1 && (best == null || key > best)) {
        best = key;
      }
    }
    return best;
  }

  /// In goal reading, a page whose end has been scrolled to was read
  /// through: it counts, even if it was never long at the top. [through] is
  /// the last ayah reached (the whole list when it is pulled past its end).
  Future<void> _countReached(int? through) async {
    // Read to its last ayah: the Surah finished badge (once ever).
    final count = ref.read(surahAyatProvider(widget.surah)).value?.length;
    if (through != null && count != null && through >= count) {
      ref.read(badgesProvider.notifier).earn(BadgeId.surah);
    }
    if (widget.goal.isEmpty || through == null) return;
    final ends = ref.read(surahPageEndsProvider(widget.surah)).value;
    for (final MapEntry(key: ayah, value: ended) in (ends ?? {}).entries) {
      if (ayah <= through && _passed.add(ended)) {
        await _tracker.passed(ended, goal: widget.goal);
      }
    }
  }

  /// [scrolled]: the person scrolled here (on opening, what is already on
  /// screen is not yet read).
  Future<void> _saveTop({bool scrolled = false}) async {
    final ayat = ref.read(surahAyatProvider(widget.surah)).value;
    final top = _visibleTop() ?? _topAyah;
    if (ayat == null || top == null || top > ayat.length) return;
    _topAyah = top;
    final ayahId = ayat[top - 1].a.ayahId;
    // Goal reading keeps its own place, apart from normal reading.
    if (widget.goal.isEmpty) {
      await saveLastRead(ref.read(userDbProvider), ayahId);
    }
    // Reading time is counted on the mushaf page of the ayah at the top.
    final page = await ref.read(mushafPageOfProvider(ayahId).future);
    if (page != null && mounted) _tracker.show(page, goal: widget.goal);
    if (scrolled && mounted) await _countReached(_visibleEnd());
  }

  /// The goal's portion ends in this surah: no next surah to pull to.
  bool get _endsHere => widget.end != null && widget.end!.$1 <= widget.surah;

  /// Past the end of the list: the pull fills; let go past the mark and the
  /// next surah opens.
  bool _onScroll(ScrollNotification n) {
    if (widget.surah >= 114 || _leaving || _endsHere) return false;
    final m = n.metrics;
    final over = (m.pixels - m.maxScrollExtent).clamp(0.0, double.infinity);
    final was = _pull.value;
    _pull.value = (over / _pullToOpen).clamp(0.0, 1.2);
    if (was < 1 && _pull.value >= 1) HapticFeedback.selectionClick();
    final released =
        n is ScrollUpdateNotification && n.dragDetails == null ||
        n is ScrollEndNotification;
    if (released && _pull.value >= 1) {
      _leaving = true;
      HapticFeedback.mediumImpact();
      // Pulled past the end: the surah's last page was read to its end.
      unawaited(_countReached(1 << 30));
      final next = widget.onNextSurah;
      if (next != null) {
        next();
      } else {
        context.replace('/quran/${widget.surah + 1}/1');
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final settings = ref.watch(readingSettingsProvider);
    final surahs = ref.watch(surahsProvider).value;
    final ayat = ref.watch(surahAyatProvider(widget.surah)).value;
    final playing = ref.watch(quranPlayerProvider);
    final hintClosed = ref.watch(readerHintClosedProvider);
    if (surahs == null || ayat == null) {
      return const Center(child: AppLoading());
    }
    if (!_savedOpening) {
      // Opening an ayah counts as reading it, even before any scrolling.
      _savedOpening = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _saveTop());
    }
    final s = surahs[widget.surah - 1];
    // In goal reading the mushaf pages are marked: where each one ends.
    final pageEnds = widget.goal.isEmpty
        ? const <int, int>{}
        : ref.watch(surahPageEndsProvider(widget.surah)).value ??
              const <int, int>{};
    final start = (widget.ayah.clamp(1, ayat.length)) - 1;
    // A goal's portion shows only its own ayat.
    final before = widget.end == null ? start : 0;
    final shown = _endsHere
        ? (widget.end!.$2 - 1).clamp(start + 1, ayat.length)
        : ayat.length;
    final pad = MediaQuery.viewPaddingOf(context);

    final ribbonAyah = ref.watch(ribbonProvider).value?.ayahId;
    Widget tile(int i) {
      final row = ayat[i];
      final isPlaying =
          playing != null &&
          playing.surah == widget.surah &&
          playing.ayah == row.a.ayah;
      final tileWidget = _AyahTile(
        key: _keyFor(row.a.ayah),
        row: row,
        palette: p,
        settings: settings,
        highlighted: isPlaying,
        ribbon: ribbonAyah == row.a.ayahId,
        surahName: s.nameAr,
        onOptions: () {
          HapticFeedback.lightImpact();
          ref.read(readerHintClosedProvider.notifier).close();
          showAyahOptions(context, surah: s, row: row, palette: p);
        },
      );
      final endsPage = pageEnds[row.a.ayah];
      if (endsPage == null) return tileWidget;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tileWidget,
          _PageEnd(page: endsPage, palette: p),
        ],
      );
    }

    final topBar = Container(
      color: p.bg,
      padding: EdgeInsets.fromLTRB(20, pad.top + 4, 20, 8),
      child: Row(
        spacing: 10,
        children: [
          RoundIconButton(
            icon: Icons.chevron_left_rounded,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            background: p.surface,
            foreground: p.ink,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/quran'),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  s.nameTranslit,
                  style: t.text.labelL.copyWith(color: p.ink),
                ),
                Text(
                  l.readerSurahMeta(s.nameEn, s.ayahCount),
                  style: t.text.caption.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
          RoundIconButton(
            icon: Icons.text_fields_rounded,
            label: l.readerSettingsButton,
            background: p.surface,
            onPressed: () => showReadingSettings(
              context,
              preview: ayat[(_topAyah ?? 1) - 1],
            ),
            child: Text('Aa', style: t.text.labelL.copyWith(color: p.ink)),
          ),
          RoundIconButton(
            icon: Icons.play_arrow_rounded,
            label: l.readerPlay,
            background: p.surface,
            foreground: p.accent,
            onPressed: () => playAndOpen(
              context,
              ref,
              widget.surah,
              _visibleTop() ?? _topAyah ?? 1,
              waqfAllowed: true,
            ),
          ),
          RoundIconButton(
            icon: Icons.repeat_rounded,
            label: l.repeatTitle,
            background: p.surface,
            foreground: p.ink,
            onPressed: () => showRepeatSheet(
              context,
              surah: widget.surah,
              ayah: _visibleTop() ?? _topAyah ?? 1,
              waqfAllowed: true,
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        Column(
          children: [
            topBar,
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n is ScrollEndNotification) _saveTop(scrolled: true);
                  return _onScroll(n);
                },
                child: CustomScrollView(
                  key: _listKey,
                  controller: _scroll,
                  // A spring at the ends, so the last ayah can be pulled
                  // past to reach the next surah.
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  center: _centre,
                  slivers: [
                    // No side padding here: each ayah pads its own content,
                    // so the playing highlight reaches the screen edges.
                    SliverPadding(
                      padding: EdgeInsets.zero,
                      sliver: SliverList.builder(
                        itemCount: before,
                        itemBuilder: (_, i) => tile(start - 1 - i),
                      ),
                    ),
                    SliverPadding(
                      key: _centre,
                      padding: EdgeInsets.only(bottom: pad.bottom + 96),
                      sliver: SliverList.builder(
                        itemCount: shown - start + 1,
                        itemBuilder: (_, i) => start + i < shown
                            ? tile(start + i)
                            : widget.surah < 114 && !_endsHere
                            ? _NextSurah(
                                name: surahs[widget.surah].nameTranslit,
                                pull: _pull,
                                palette: p,
                              )
                            : const SizedBox(height: 24),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: pad.bottom + 16,
          child: const Center(child: MiniPlayer()),
        ),
        // First time only: show how to open an ayah's options.
        if (!hintClosed)
          Positioned.fill(
            child: GestureTutorial(
              label: AppLocalizations.of(context).readerTutorial,
              onClose: () =>
                  ref.read(readerHintClosedProvider.notifier).close(),
            ),
          ),
      ],
    );
  }
}

/// A first-time walkthrough: a hand taps (reader) or swipes (mushaf).
/// Tap anywhere (or "Got it") to close; it never shows again.
class GestureTutorial extends StatefulWidget {
  const GestureTutorial({
    super.key,
    required this.label,
    required this.onClose,
    this.swipe = false,
  });

  final String label;
  final VoidCallback onClose;

  /// Swipe left to right (the next page in a mushaf) instead of a tap.
  final bool swipe;

  @override
  State<GestureTutorial> createState() => _GestureTutorialState();
}

class _GestureTutorialState extends State<GestureTutorial>
    with SingleTickerProviderStateMixin {
  /// One cycle: a tap, then a pause.
  late final _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  var _rounds = 0;

  @override
  void initState() {
    super.initState();
    _cycle.addStatusListener((s) {
      // Repeats a few times, then rests (no endless animation).
      if (s == AnimationStatus.completed && ++_rounds < 6 && mounted) {
        _cycle.forward(from: 0);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) &&
        !_cycle.isAnimating &&
        _rounds == 0) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _cycle.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  void _close() => widget.onClose();

  /// The hand presses, drags right across with a fading trail, lifts.
  Widget _swipeHand(double v) {
    final move = Curves.easeInOutCubic.transform(
      ((v - 0.12) / 0.5).clamp(0.0, 1.0),
    );
    final down = v < 0.12
        ? v / 0.12
        : v < 0.62
        ? 1.0
        : (1 - (v - 0.62) / 0.12).clamp(0.0, 1.0);
    final x = -50 + 100 * move;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (down > 0 && move > 0)
          Positioned(
            left: 70 - 50 - 4,
            top: 30,
            child: Container(
              width: 100 * move + 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0),
                    Colors.white.withValues(alpha: 0.7 * down),
                  ],
                ),
              ),
            ),
          ),
        Transform.translate(
          offset: Offset(x + 8, 14 + 6 * down),
          child: Transform.scale(
            scale: 1 - 0.12 * down,
            child: const Icon(
              Icons.touch_app_rounded,
              size: 76,
              color: Colors.white,
              shadows: [Shadow(color: Color(0x66000000), blurRadius: 12)],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.45),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              // The hand taps; the tap sends out a ring.
              SizedBox.square(
                dimension: 140,
                child: AnimatedBuilder(
                  animation: _cycle,
                  builder: (_, _) {
                    final v = _cycle.value;
                    if (widget.swipe) return _swipeHand(v);
                    // A tap at 10% of the cycle.
                    double press(double at) {
                      final d = (v - at).abs() / 0.07;
                      return d >= 1 ? 0 : 1 - d;
                    }

                    double ring(double at) =>
                        v < at ? 0 : ((v - at) / 0.35).clamp(0.0, 1.0);
                    final down = press(0.10);
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final at in [0.10])
                          if (ring(at) > 0 && ring(at) < 1)
                            Positioned(
                              top: 22 - 30 * ring(at),
                              left: 36 - 30 * ring(at),
                              child: Container(
                                width: 28 + 60 * ring(at),
                                height: 28 + 60 * ring(at),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(
                                      alpha: 0.85 * (1 - ring(at)),
                                    ),
                                    width: 2.5,
                                  ),
                                ),
                              ),
                            ),
                        Transform.translate(
                          offset: Offset(8, 14 + 6 * down),
                          child: Transform.scale(
                            scale: 1 - 0.12 * down,
                            child: const Icon(
                              Icons.touch_app_rounded,
                              size: 76,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Color(0x66000000),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ).enter(
                context,
                duration: const Duration(milliseconds: 380),
                scaleFrom: 0.8,
              ),
              const SizedBox(height: 12),
              // On a dark pill so it reads over any text behind.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: c.hero1.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: t.text.labelL.copyWith(color: Colors.white),
                ),
              ).enter(context, delay: const Duration(milliseconds: 150)),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: c.hero1,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(120, 44),
                ),
                onPressed: _close,
                child: Text(l.readerTutorialDone),
              ).enter(context, delay: const Duration(milliseconds: 250)),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

/// One ayah: number, Arabic and (optionally) the translation. The basmala
/// sits above the first ayah where the pack has one.
class _AyahTile extends StatelessWidget {
  const _AyahTile({
    super.key,
    required this.row,
    required this.palette,
    required this.settings,
    required this.highlighted,
    required this.onOptions,
    required this.surahName,
    this.ribbon = false,
  });

  /// The ribbon is on this ayah.
  final bool ribbon;

  final AyatOfSurahResult row;
  final ReaderPalette palette;
  final ReadingSettings settings;
  final bool highlighted;

  final String surahName;

  /// Tap: the ayah's options.
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final tile = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOptions,
      // The highlight fills the full width; only the content is padded.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: easeOutStrong,
        color: highlighted ? p.accentsoft : p.bg.withValues(alpha: 0),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.line)),
          ),
          child: AyahBody(
            row: row,
            palette: p,
            settings: settings,
            surahName: surahName,
            allowTajweed: true,
          ),
        ),
      ),
    );
    if (!ribbon) return tile;
    return Stack(
      children: [
        tile,
        PositionedDirectional(
          top: 0,
          start: 4,
          child: RibbonMark(color: p.gold, width: 8, height: 26),
        ),
      ],
    );
  }
}

/// The ayah's content, shared by the reader, the options card and previews.
class AyahBody extends ConsumerWidget {
  const AyahBody({
    super.key,
    required this.row,
    required this.palette,
    required this.settings,
    this.maxArabicLines,
    this.surahName,
    this.allowTajweed = false,
    this.bismillah = true,
  });

  /// Shows the bismillah above a surah's first ayah (not in a quote).
  final bool bismillah;

  final AyatOfSurahResult row;
  final ReaderPalette palette;
  final ReadingSettings settings;
  final int? maxArabicLines;

  /// Draws the ayah with tajweed colours (DigitalKhatt) when the reader's
  /// setting is on: the reader list and its settings preview only.
  final bool allowTajweed;

  /// The surah's Arabic name: shown in an ornate title above its first ayah.
  final String? surahName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = ref.watch(quranDisplayProvider);
    final t = context.tokens;
    final p = palette;
    final a = row.a;
    final tajweed = allowTajweed && settings.ayahTajweed;
    final theme = settings.themeFor(Theme.of(context).brightness);
    // DigitalKhatt is drawn by its engine; until the shaper and the pack's
    // 1441 text are ready, Uthmanic Hafs stands in.
    final dk = display.font.ownEngine;
    final dkText = dk
        ? (ref.watch(dkAyahTextsProvider).value ?? const {})[a.ayahId]
        : null;
    final shaper = dk ? ref.watch(dkShaperProvider).value : null;
    final spans = tajweed && !dk
        ? (ref.watch(tajweedOfSurahProvider((display.script, a.surah))).value ??
                  const {})[a.ayahId] ??
              const <TajweedSpan>[]
        : const <TajweedSpan>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (a.ayah == 1 && surahName != null)
          _SurahTitle(surah: a.surah, palette: p),
        if (bismillah && a.ayah == 1 && a.bismillah != null)
          Text(
            a.bismillah!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: t.text.arabicM.copyWith(
              color: p.ink,
              fontSize: settings.arabicSize * 0.8,
            ),
          ),
        if (dkText != null && shaper != null)
          DkAyahText(
            shaper: shaper,
            ayahId: a.ayahId,
            text: dkText,
            ayah: a.ayah,
            fontSize: settings.arabicSize,
            ink: p.ink,
            label: a.textUthmani,
            maxLines: maxArabicLines,
            tajweed: tajweed,
            theme: theme,
            onTapColour: (rgb) {
              final rule = TajweedRule.ofDigitalKhatt(rgb);
              if (rule != null) showTajweedRules(context, [rule]);
            },
          )
        else
          // The number follows the text in the font's end-of-ayah sign, as in
          // print, so the Arabic has the full width.
          TajweedText(
            text: display.text(a.ayahId, a.textUthmani),
            end: display.end(a.ayah),
            spans: spans,
            endColour: p.gold,
            theme: theme,
            maxLines: maxArabicLines,
            style: display
                .style(t.text.arabicL)
                .copyWith(color: p.ink, fontSize: settings.arabicSize),
            onTapRules: (rules) => showTajweedRules(context, rules),
          ),
        if (settings.transliteration)
          if (ref
                  .watch(transliterationOfSurahProvider(a.surah))
                  .value?[a.ayahId]
              case final translit?)
            Text(
              translit,
              style: t.text.bodyM.copyWith(
                color: p.ink,
                fontStyle: FontStyle.italic,
                fontSize: settings.translationSize,
              ),
            ),
        if (settings.showTranslation)
          if ((settings.translation == defaultTranslation
                  ? row.translation
                  : ref
                        .watch(
                          translationOfSurahProvider((
                            settings.translation,
                            a.surah,
                          )),
                        )
                        .value?[a.ayahId])
              case final text?)
            Text(
              text,
              style: t.text.bodyM.copyWith(
                color: p.muted,
                fontSize: settings.translationSize,
              ),
            ),
      ],
    );
  }
}

/// The surah's name in an illuminated title panel, above its first ayah.
class _SurahTitle extends StatelessWidget {
  const _SurahTitle({required this.surah, required this.palette});
  final int surah;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    // KFGQPC's surah header: the name in its coloured frame, one glyph.
    child: FittedBox(
      fit: BoxFit.fitWidth,
      child: Text(
        surahHeaderGlyph(surah),
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: surahHeaderFont,
          fontSize: 120,
          height: 1.1,
          color: palette.ink,
        ),
      ),
    ),
  );
}

/// Under the last ayah: the next surah's name, and a ring that fills as the
/// list is pulled past its end, springing a little when it is full.
class _NextSurah extends StatelessWidget {
  const _NextSurah({
    required this.name,
    required this.pull,
    required this.palette,
  });
  final String name;
  final ValueListenable<double> pull;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = palette;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: ValueListenableBuilder<double>(
        valueListenable: pull,
        builder: (context, v, _) {
          final ready = v >= 1;
          return Column(
            spacing: 10,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: ready ? 1.15 : 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: SizedBox.square(
                  dimension: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: v.clamp(0.0, 1.0),
                        strokeWidth: 3,
                        color: p.accent,
                        backgroundColor: p.ink.withValues(alpha: 0.08),
                      ),
                      Icon(
                        ready
                            ? Icons.check_rounded
                            : Icons.keyboard_double_arrow_down_rounded,
                        color: p.accent,
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                ready ? l.readerReleaseNext(name) : l.readerPullNext(name),
                style: t.text.labelL.copyWith(color: p.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// In goal reading: where a mushaf page ends (approximately: after the last
/// ayah completed on it).
class _PageEnd extends StatelessWidget {
  const _PageEnd({required this.page, required this.palette});
  final int page;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        spacing: 10,
        children: [
          Expanded(child: Divider(color: p.accent.withValues(alpha: 0.4))),
          Text(
            AppLocalizations.of(context).readerPageEnd(page),
            style: t.text.caption.copyWith(color: p.accent),
          ),
          Expanded(child: Divider(color: p.accent.withValues(alpha: 0.4))),
        ],
      ),
    );
  }
}
