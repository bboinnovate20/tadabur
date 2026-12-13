import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../data/choices/choices.dart';
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../quran/choice_sheet.dart';
import '../quran/quran_ayah_arabic.dart';
import '../quran/reading_settings.dart'
    show PlayerLine, readingSettingsProvider;
import '../quran/widgets/quran_widgets.dart';
import 'quran_player.dart';
import 'repeat_sheet.dart';

/// Opens the full player (Figma 31) over everything.
void openPlayer(BuildContext context) => unawaited(context.push('/player'));

/// Starts recitation and opens the full player, so pausing is always one
/// tap away.
Future<void> playAndOpen(
  BuildContext context,
  WidgetRef ref,
  int surah,
  int ayah, {
  bool waqfAllowed = false,
}) async {
  unawaited(HapticFeedback.selectionClick());
  final player = ref.read(quranPlayerProvider.notifier);
  final go = player.playFrom(surah, ayah, waqfAllowed: waqfAllowed);
  if (context.mounted) openPlayer(context);
  await go;
}

/// The full player (Figma 31 · Quran · Audio player): the ayah being recited
/// between its neighbours, the reciter, progress in the ayah, play/pause,
/// previous/next, and speed, repeat and range.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final s = ref.watch(quranPlayerProvider);
    final pad = MediaQuery.viewPaddingOf(context);
    // System back does exactly what the chevron does: the player slides
    // down (no predictive-back peek at the screen underneath).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.pop();
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.hero2, c.hero1],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, pad.top + 16, 20, pad.bottom + 20),
            child: s == null
                ? Align(
                    alignment: Alignment.topLeft,
                    child: _RoundButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      label: l.audioClose,
                      onTap: () => context.pop(),
                    ),
                  )
                : _Player(state: s),
          ),
        ),
        backgroundColor: c.hero1,
      ),
    );
  }
}

class _Player extends ConsumerWidget {
  const _Player({required this.state});
  final PlaybackState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final s = state;
    final onHero = c.onhero;
    final player = ref.read(quranPlayerProvider.notifier);
    final surahs = ref.watch(surahsProvider).value;
    final name = surahs == null ? '' : surahs[s.surah - 1].nameTranslit;
    // "2:3 · waqf 1 of 3 · 2 of ∞": where it is, and which time.
    final refLabel = [
      '${s.surah}:${s.ayah}',
      if (s.pieces > 1) l.audioPieceOf(s.piece + 1, s.pieces),
      if (s.ayahTimes != 1)
        l.audioRound(s.ayahRound, s.ayahTimes == 0 ? '∞' : '${s.ayahTimes}'),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top: close, what is playing, more.
        Row(
          children: [
            _RoundButton(
              icon: Icons.keyboard_arrow_down_rounded,
              label: l.audioClose,
              onTap: () => context.pop(),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    l.audioNowPlaying.toUpperCase(),
                    style: t.text.overline.copyWith(color: c.gold),
                  ),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.labelL.copyWith(color: onHero),
                  ),
                ],
              ),
            ),
            _RoundButton(
              icon: Icons.more_horiz_rounded,
              label: l.audioMore,
              onTap: () => _more(context, ref),
            ),
          ],
        ),
        // Every ayah of the surah, scrolling like synced lyrics: the one
        // being recited centred and bright, the rest faded.
        Expanded(child: _AyahScroll(state: s)),
        const SizedBox(height: 12),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              refLabel,
              style: t.text.caption.copyWith(
                color: c.gold,
                fontFeatures: tabular,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Reciter, and the player's settings.
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => showPlayerSettings(context),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.gold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic_none_rounded,
                  size: 18,
                  color: Color(0xFF16123A),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      choiceOf(
                        reciterChoices,
                        ref.watch(readingSettingsProvider).reciter,
                      ).name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.labelL.copyWith(color: onHero),
                    ),
                    Text(
                      l.audioMurattal,
                      style: t.text.caption.copyWith(
                        color: onHero.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.tune_rounded,
                color: onHero,
                semanticLabel: l.playerSettings,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _Progress(state: s),
        const SizedBox(height: 18),
        // Previous · play/pause · next.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 28,
          children: [
            _RoundButton(
              icon: Icons.skip_previous_rounded,
              label: l.audioPrevious,
              size: 52,
              onTap: player.previous,
            ),
            Semantics(
              button: true,
              label: s.playing ? l.audioPause : l.readerPlay,
              excludeSemantics: true,
              child: PressScale(
                child: Material(
                  color: onHero,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      player.toggle();
                    },
                    child: SizedBox.square(
                      dimension: 76,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        transitionBuilder: (child, a) =>
                            ScaleTransition(scale: a, child: child),
                        child: Icon(
                          s.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          key: ValueKey(s.playing),
                          size: 34,
                          color: c.hero1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _RoundButton(
              icon: Icons.skip_next_rounded,
              label: l.audioNext,
              size: 52,
              onTap: player.next,
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Speed · repeat · range.
        Row(
          spacing: 12,
          children: [
            _Chip(
              icon: Icons.speed_rounded,
              label: l.audioSpeed(
                s.speed.toStringAsFixed(s.speed % 1 == 0 ? 1 : 2),
              ),
              onTap: player.cycleSpeed,
            ),
            _Chip(
              icon: Icons.repeat_rounded,
              label: s.wholeSurah
                  ? l.repeatTitle
                  : s.from == s.to
                  ? '${s.surah}:${s.from}'
                  : '${s.surah}:${s.from}–${s.to}',
              on: !s.wholeSurah || s.repeats,
              onTap: () => showRepeatSheet(
                context,
                surah: s.surah,
                ayah: s.ayah,
                waqfAllowed: s.waqfAllowed,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// "…": stop the recitation and close the player.
  Future<void> _more(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final stop = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.stop_rounded),
          title: Text(l.audioStop),
          onTap: () => Navigator.of(context).pop(true),
        ),
      ),
    );
    if (stop == true) {
      await ref.read(quranPlayerProvider.notifier).close();
      if (context.mounted) context.pop();
    }
  }
}

/// The surah's ayat in a column, like the onboarding picker (screen 03):
/// whichever ayah is at the centre is bright and full size, the others fade
/// and shrink with their distance from it, frame by frame. While reciting,
/// the current ayah glides to the centre. Touching the list (a drag or a tap)
/// pauses the recitation, settles on the ayah nearest the centre and makes it
/// the current one, so Play continues from what is on screen. Sizes never
/// change (only opacity and a visual scale), so nothing reflows.
class _AyahScroll extends ConsumerStatefulWidget {
  const _AyahScroll({required this.state});
  final PlaybackState state;

  @override
  ConsumerState<_AyahScroll> createState() => _AyahScrollState();
}

class _AyahScrollState extends ConsumerState<_AyahScroll> {
  final _scroll = ScrollController();
  final _keys = <int, GlobalKey>{};
  final _viewport = GlobalKey();
  var _touching = false;
  var _placed = false;

  GlobalKey _key(int ayah) => _keys.putIfAbsent(ayah, GlobalKey.new);

  @override
  void didUpdateWidget(_AyahScroll old) {
    super.didUpdateWidget(old);
    if (old.state.ayah != widget.state.ayah ||
        old.state.surah != widget.state.surah) {
      _centre(widget.state.ayah);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Glides [ayah] to the centre (instantly the first time).
  void _centre(int ayah, {bool instant = false}) {
    if (_touching) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[ayah]?.currentContext;
      if (ctx == null || !mounted) return;
      final still = instant || MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: still ? Duration.zero : const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      ).then((_) {
        // Lines measure themselves after layout; redraw once with positions.
        if (mounted) setState(() {});
      });
    });
  }

  /// The ayah whose middle is nearest the middle of the list.
  int? _nearest() {
    final vp = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (vp == null || !vp.hasSize) return null;
    final mid = vp.localToGlobal(vp.size.center(Offset.zero)).dy;
    int? best;
    var bestD = double.infinity;
    for (final e in _keys.entries) {
      final box = e.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize || !box.attached) continue;
      final y = box.localToGlobal(box.size.center(Offset.zero)).dy;
      final d = (y - mid).abs();
      if (d < bestD) {
        bestD = d;
        best = e.key;
      }
    }
    return best;
  }

  /// Settles on [ayah]: centres it and makes it the current one, paused.
  Future<void> _settleOn(int ayah) async {
    _touching = false;
    final player = ref.read(quranPlayerProvider.notifier);
    if (ayah != widget.state.ayah) {
      await player.cue(ayah);
    } else {
      _centre(ayah);
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _touching = true;
      HapticFeedback.selectionClick();
      ref.read(quranPlayerProvider.notifier).pause();
    } else if (n is ScrollEndNotification && _touching) {
      final a = _nearest();
      if (a != null) _settleOn(a);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = widget.state;
    final ayat = ref.watch(surahAyatProvider(s.surah)).value;
    if (ayat == null) return const SizedBox.shrink();
    // Under the Arabic: the translation, the transliteration, or nothing.
    final settings = ref.watch(readingSettingsProvider);
    final under = switch (settings.playerLine) {
      PlayerLine.none => const <int, String>{},
      PlayerLine.translation =>
        ref
                .watch(
                  translationOfSurahProvider((settings.translation, s.surah)),
                )
                .value ??
            const <int, String>{},
      PlayerLine.transliteration =>
        ref.watch(transliterationOfSurahProvider(s.surah)).value ??
            const <int, String>{},
    };
    if (!_placed) {
      _placed = true;
      _centre(s.ayah, instant: true);
    }
    final onHero = t.color.onhero;
    return LayoutBuilder(
      builder: (context, box) => ShaderMask(
        // Soft fade at the top and bottom edges.
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x00000000),
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000),
          ],
          stops: [0, 0.12, 0.88, 1],
        ).createShader(r),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            key: _viewport,
            controller: _scroll,
            padding: EdgeInsets.symmetric(vertical: box.maxHeight * 0.4),
            child: Column(
              children: [
                for (var n = 1; n <= ayat.length; n++)
                  _AyahLine(
                    key: _key(n),
                    ayah: ayat[n - 1].a,
                    sub: under[ayat[n - 1].a.ayahId],
                    scroll: _scroll,
                    viewport: _viewport,
                    color: onHero,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      ref.read(quranPlayerProvider.notifier).pause();
                      _touching = false;
                      _settleOn(n);
                      _centre(n);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One ayah; its opacity and scale follow its distance from the centre of
/// [viewport], updated as [scroll] moves.
class _AyahLine extends StatelessWidget {
  const _AyahLine({
    super.key,
    required this.ayah,
    this.sub,
    required this.scroll,
    required this.viewport,
    required this.color,
    required this.onTap,
  });
  final AyahData ayah;

  /// The translation or transliteration under the Arabic.
  final String? sub;
  final ScrollController scroll;
  final GlobalKey viewport;
  final Color color;
  final VoidCallback onTap;

  /// 0 at the centre, 1 at about one ayah away (capped).
  double _distance(BuildContext context) {
    final me = context.findRenderObject() as RenderBox?;
    final vp = viewport.currentContext?.findRenderObject() as RenderBox?;
    if (me == null || vp == null || !me.hasSize || !vp.hasSize) return 1;
    final y = me.localToGlobal(me.size.center(Offset.zero)).dy;
    final mid = vp.localToGlobal(vp.size.center(Offset.zero)).dy;
    final reach = (me.size.height / 2 + 60).clamp(80.0, 220.0);
    return ((y - mid).abs() / reach).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: AnimatedBuilder(
          animation: scroll,
          builder: (context, child) {
            final d = Curves.easeOut.transform(_distance(context));
            return Opacity(
              opacity: 1 - 0.68 * d,
              child: Transform.scale(scale: 1 - 0.1 * d, child: child),
            );
          },
          child: Column(
            spacing: 6,
            children: [
              QuranAyahArabic(
                ayahId: ayah.ayahId,
                ayah: ayah.ayah,
                uthmani: ayah.textUthmani,
                fontSize: 26,
                color: color,
              ),
              if (sub case final line?)
                Text(
                  line,
                  textAlign: TextAlign.center,
                  style: t.text.bodyM.copyWith(
                    color: color.withValues(alpha: 0.8),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Progress in the ayah being recited: track, time, "Ayah n of m", length.
class _Progress extends ConsumerWidget {
  const _Progress({required this.state});
  final PlaybackState state;

  static String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final onHero = c.onhero;
    final pos = ref.watch(audioPositionProvider).value ?? Duration.zero;
    final len = ref.watch(audioDurationProvider).value;
    final share = len == null || len.inMilliseconds == 0
        ? 0.0
        : (pos.inMilliseconds / len.inMilliseconds).clamp(0.0, 1.0);
    final caption = t.text.caption.copyWith(
      color: onHero.withValues(alpha: 0.7),
      fontFeatures: tabular,
    );
    return Column(
      spacing: 8,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: onHero.withValues(alpha: 0.18)),
                ),
                FractionallySizedBox(
                  widthFactor: share,
                  heightFactor: 1,
                  child: ColoredBox(color: c.gold),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Text(_fmt(pos), style: caption),
            Expanded(
              child: Text(
                l.audioAyahOf(state.ayah, state.ayahCount),
                textAlign: TextAlign.center,
                style: caption,
              ),
            ),
            Text(len == null ? '' : _fmt(len), style: caption),
          ],
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 40,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final onHero = context.tokens.color.onhero;
    return RoundIconButton(
      icon: icon,
      label: label,
      size: size,
      background: onHero.withValues(alpha: 0.12),
      foreground: onHero,
      onPressed: onTap,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    // Dark ink on gold when on; light on a soft panel when off.
    final fg = on ? const Color(0xFF16123A) : c.onhero;
    return Expanded(
      child: PressScale(
        child: Material(
          color: on ? c.gold : c.onhero.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(icon, size: 16, color: fg),
                    Text(
                      label,
                      style: t.text.labelM.copyWith(
                        color: fg,
                        fontFeatures: tabular,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What shows under the Arabic while playing, and who recites.
Future<void> showPlayerSettings(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => const _PlayerSettings(),
    );

class _PlayerSettings extends ConsumerWidget {
  const _PlayerSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final s = ref.watch(readingSettingsProvider);
    final n = ref.read(readingSettingsProvider.notifier);
    final reciter = choiceOf(reciterChoices, s.reciter);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.playerSettings,
                  style: t.text.displayM.copyWith(color: c.ink),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.readerDone),
              ),
            ],
          ),
          Text(
            l.playerUnderArabic.toUpperCase(),
            style: t.text.overline.copyWith(color: c.muted),
          ),
          SegmentedButton<PlayerLine>(
            segments: [
              ButtonSegment(
                value: PlayerLine.none,
                label: Text(l.playerLineNone),
              ),
              ButtonSegment(
                value: PlayerLine.translation,
                label: Text(l.readerTranslationPick),
              ),
              ButtonSegment(
                value: PlayerLine.transliteration,
                label: Text(l.readerTransliteration),
              ),
            ],
            selected: {s.playerLine},
            showSelectedIcon: false,
            onSelectionChanged: (v) =>
                n.update((x) => x.copyWith(playerLine: v.first)),
          ),
          const SizedBox(height: 6),
          Text(
            l.readerReciter.toUpperCase(),
            style: t.text.overline.copyWith(color: c.muted),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              reciter.name,
              style: t.text.labelL.copyWith(color: c.ink),
            ),
            subtitle: Text(
              reciter.credit,
              style: t.text.caption.copyWith(color: c.muted),
            ),
            trailing: ChoicePackStatus(pack: reciterPack(s.reciter)),
            onTap: () => showChoiceSheet(
              context,
              title: l.readerReciter,
              choices: reciterChoices,
              selected: s.reciter,
              packOf: reciterPack,
              onPick: (id) {
                n.update((x) => x.copyWith(reciter: id));
                // Heard from the next ayah on: reload where it is.
                final p = ref.read(quranPlayerProvider);
                if (p != null) ref.read(quranPlayerProvider.notifier).reload();
              },
            ),
          ),
        ],
      ),
    );
  }
}
