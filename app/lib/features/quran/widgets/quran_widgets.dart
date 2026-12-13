import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../components/platform/app_loading.dart';
import '../../../data/packs/pack_providers.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';

const tabular = [FontFeature.tabularFigures()];

/// The eight-pointed star that carries ayah, surah and juz numbers.
class NumberBadge extends StatelessWidget {
  const NumberBadge({
    super.key,
    required this.number,
    this.size = 36,
    this.fill,
    this.stroke,
    this.ink,
  });

  final int number;
  final double size;
  final Color? fill, stroke, ink;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StarPainter(fill ?? c.goldsoft, stroke ?? c.gold),
        child: Center(
          child: Text(
            '$number',
            textScaler: TextScaler.noScaling,
            style: t.text.caption.copyWith(
              color: ink ?? c.goldink,
              fontSize: number > 99 ? size * 0.28 : size * 0.34,
              height: 1,
              fontFeatures: tabular,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.fill, this.stroke);
  final Color fill, stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 * 0.92, inner = r * 0.82;
    final centre = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final a = -math.pi / 2 + i * math.pi / 8;
      final d = i.isEven ? r : inner;
      final p = centre + Offset(math.cos(a) * d, math.sin(a) * d);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill || old.stroke != stroke;
}

/// A round 40 px icon button (top bars, sheets).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
    this.child,
    this.size = 40,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? background, foreground;

  /// Diameter; the icon scales with it.
  final double size;

  /// Shown instead of [icon] (e.g. the "Aa" text button).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        child: Material(
          color: background ?? c.surface,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child:
                    child ??
                    Icon(icon, size: size / 2, color: foreground ?? c.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [ready] once pack [packId] is downloaded; until then the download's
/// progress, or a retry button if it failed.
class PackGate extends ConsumerWidget {
  const PackGate({
    super.key,
    required this.packId,
    required this.ready,
    this.foreground,
  });

  final String packId;
  final WidgetBuilder ready;
  final Color? foreground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(packProvider(packId));
    if (state is PackReady) return ready(context);
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    String mb(int bytes) => (bytes / 1e6).toStringAsFixed(1);
    final ink = foreground ?? c.ink;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.space.xl),
        child: switch (state) {
          PackFailed() => Column(
            mainAxisSize: MainAxisSize.min,
            spacing: t.space.m,
            children: [
              Text(
                l.quranDownloadFailed,
                style: t.text.labelL.copyWith(color: ink),
              ),
              OutlinedButton(
                onPressed: () =>
                    ref.read(packProvider(packId).notifier).retry(),
                child: Text(l.quranTryAgain),
              ),
            ],
          ),
          PackDownloading(:final received, :final total, :final fraction) =>
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: t.space.s,
              children: [
                SizedBox(
                  width: 220,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 6,
                      color: c.accent,
                      backgroundColor: c.accentsoft,
                    ),
                  ),
                ),
                Text(
                  l.quranDownloadProgress(mb(received), mb(total)),
                  style: t.text.caption.copyWith(
                    color: c.muted,
                    fontFeatures: tabular,
                  ),
                ),
              ],
            ),
          _ => const AppLoading(size: 24),
        },
      ),
    );
  }
}

/// The ribbon where it lies: a strip hanging from the top with a notched end,
/// like the ribbon in a printed mushaf. Grows down when it is placed.
class RibbonMark extends StatelessWidget {
  const RibbonMark({
    super.key,
    required this.color,
    this.width = 10,
    this.height = 40,
  });
  final Color color;
  final double width, height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: easeOutStrong,
      builder: (_, v, _) => ClipPath(
        clipper: const _RibbonClip(),
        child: SizedBox(
          width: width,
          height: height * v,
          child: ColoredBox(color: color),
        ),
      ),
    ),
  );
}

class _RibbonClip extends CustomClipper<Path> {
  const _RibbonClip();

  @override
  Path getClip(Size s) {
    final notch = math.min(s.width * 0.6, s.height);
    return Path()
      ..lineTo(s.width, 0)
      ..lineTo(s.width, s.height)
      ..lineTo(s.width / 2, s.height - notch)
      ..lineTo(0, s.height)
      ..close();
  }

  @override
  bool shouldReclip(_RibbonClip old) => false;
}
