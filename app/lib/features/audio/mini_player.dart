import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../quran/widgets/quran_widgets.dart';
import 'player_screen.dart';
import 'quran_player.dart';

/// The floating pill shown while recitation is loaded: play/pause, what is
/// playing, and a close button. Tap it for the full player.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(quranPlayerProvider);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: easeOutStrong,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.3),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      ),
      child: s == null ? const SizedBox.shrink() : _Pill(state: s),
    );
  }
}

class _Pill extends ConsumerWidget {
  const _Pill({required this.state});
  final PlaybackState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value;
    final name = surahs == null ? '' : surahs[state.surah - 1].nameTranslit;
    final player = ref.read(quranPlayerProvider.notifier);
    final light = t.brightness == Brightness.light;
    final bg = light ? c.ink : c.surface;
    final onBg = light ? c.bg : c.ink;
    return GestureDetector(
      onTap: () => openPlayer(context),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: c.hero1.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
              spreadRadius: -6,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            RoundIconButton(
              icon: state.playing
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              label: state.playing ? l.audioPause : l.readerPlay,
              background: c.accent,
              foreground: c.onaccent,
              onPressed: player.toggle,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$name · ${state.surah}:${state.ayah}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.labelM.copyWith(
                      color: onBg,
                      fontFeatures: tabular,
                    ),
                  ),
                  Text(
                    ref.watch(reciterNameProvider),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.caption.copyWith(
                      color: onBg.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l.audioClose,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: onBg.withValues(alpha: 0.7),
              ),
              onPressed: player.close,
            ),
          ],
        ),
      ),
    );
  }
}
