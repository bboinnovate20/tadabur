import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/platform/app_loading.dart';
import '../../components/platform/app_surface.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';

enum RecordPillMode { ready, recording, stopped, working }

/// Scan's recorder, one pill at the bottom of the screen: discard, the live
/// waveform scrolling in from the right, stop, and send. While the clip is
/// being worked on, send turns into a spinner. Ready, the pill is one button
/// that starts recording.
class RecordPill extends StatelessWidget {
  const RecordPill({
    super.key,
    required this.mode,
    required this.levels,
    required this.onRecord,
    required this.onDiscard,
    required this.onStop,
    required this.onSend,
  });

  final RecordPillMode mode;

  /// Loudness per sample, 0–1, oldest first.
  final List<double> levels;
  final VoidCallback onRecord, onDiscard, onStop, onSend;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final light = t.brightness == Brightness.light;
    const fg = Colors.white;
    final ready = mode == RecordPillMode.ready;

    Widget round({
      required String tooltip,
      required Widget child,
      required Color color,
      VoidCallback? onTap,
    }) => Semantics(
      button: true,
      enabled: onTap != null,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(dimension: 40, child: Center(child: child)),
          ),
        ),
      ),
    );

    final row = ready
        ? Row(
            spacing: 12,
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.scanRecord,
                  style: t.text.bodyM.copyWith(
                    color: fg.withValues(alpha: 0.85),
                  ),
                ),
              ),
              round(
                tooltip: l.scanRecord,
                color: c.accent,
                onTap: onRecord,
                child: Icon(Icons.mic_rounded, color: c.onaccent, size: 22),
              ),
            ],
          )
        : Row(
            spacing: 8,
            children: [
              round(
                tooltip: mode == RecordPillMode.working
                    ? l.scanCancel
                    : l.scanDiscard,
                color: fg.withValues(alpha: 0.12),
                onTap: onDiscard,
                child: const Icon(Icons.close_rounded, color: fg, size: 20),
              ),
              Expanded(
                child: SizedBox(
                  height: 28,
                  child: CustomPaint(
                    painter: _WavePainter(
                      levels: levels,
                      color: fg.withValues(
                        alpha: mode == RecordPillMode.recording ? 0.8 : 0.45,
                      ),
                    ),
                  ),
                ),
              ),
              round(
                tooltip: l.scanStop,
                color: fg.withValues(alpha: 0.12),
                onTap: mode == RecordPillMode.recording ? onStop : null,
                child: Icon(
                  Icons.stop_rounded,
                  size: 20,
                  color: fg.withValues(
                    alpha: mode == RecordPillMode.recording ? 1 : 0.4,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: easeOutStrong,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.8, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: mode == RecordPillMode.working
                    ? const SizedBox.square(
                        key: ValueKey('working'),
                        dimension: 40,
                        child: Center(child: AppLoading(size: 22)),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('send'),
                        child: round(
                          tooltip: l.scanSend,
                          color: c.accent,
                          onTap: onSend,
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            color: c.onaccent,
                            size: 22,
                          ),
                        ),
                      ),
              ),
            ],
          );

    final content = Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(height: 40, child: row),
    );
    final pill = AppSurface(
      radius: 26,
      fallback: (child) => Material(
        color: light ? c.ink : const Color(0xFF453D86),
        shape: StadiumBorder(
          side: BorderSide(
            color: Colors.white.withValues(alpha: light ? 0 : 0.16),
          ),
        ),
        elevation: 6,
        shadowColor: c.hero1.withValues(alpha: 0.4),
        child: child,
      ),
      child: content,
    );
    return ready
        ? PressScale(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRecord,
              child: pill,
            ),
          )
        : pill;
  }
}

/// Bars for the newest samples, right-aligned; dots where there is no
/// sound yet, so the line fills in from the right as recording goes on.
class _WavePainter extends CustomPainter {
  _WavePainter({required this.levels, required this.color});
  final List<double> levels;
  final Color color;

  static const bar = 2.0, gap = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = bar;
    final slots = (size.width / (bar + gap)).floor();
    final shown = math.min(slots, levels.length);
    final mid = size.height / 2;
    for (var i = 0; i < slots; i++) {
      final x = size.width - (slots - i) * (bar + gap) + bar / 2;
      final k = i - (slots - shown);
      if (k < 0) {
        canvas.drawCircle(Offset(x, mid), 0.9, paint);
        continue;
      }
      final h = math.max(2.0, levels[levels.length - shown + k] * size.height);
      canvas.drawLine(Offset(x, mid - h / 2), Offset(x, mid + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      !identical(old.levels, levels) || old.color != color;
}
