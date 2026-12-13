import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A one-off burst of paper confetti from two cannons at the lower corners,
/// aimed up and inwards. Pieces tumble (a flip on one axis), drift with air
/// drag, fall under gravity and fade out near the end. Runs once, then paints
/// nothing. Off under reduced motion.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    super.key,
    required this.colors,
    this.delay = const Duration(milliseconds: 350),
    this.count = 90,
  });

  final List<Color> colors;
  final Duration delay;
  final int count;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final List<_Piece> _pieces;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    _pieces = [
      for (var i = 0; i < widget.count; i++)
        _Piece.random(
          r,
          fromLeft: i.isEven,
          color: widget.colors[i % widget.colors.length],
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || MediaQuery.disableAnimationsOf(context)) return;
    _started = true;
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _ConfettiPainter(_controller, _pieces),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece({
    required this.fromLeft,
    required this.angle,
    required this.speed,
    required this.spin,
    required this.flip,
    required this.size,
    required this.round,
    required this.color,
    required this.phase,
  });

  factory _Piece.random(
    math.Random r, {
    required bool fromLeft,
    required Color color,
  }) {
    // Aim up and inwards: ~55–80° above the horizontal.
    final a = (55 + r.nextDouble() * 25) * math.pi / 180;
    return _Piece(
      fromLeft: fromLeft,
      angle: a,
      speed: 900 + r.nextDouble() * 650, // px/s
      spin: (r.nextDouble() - 0.5) * 12, // rad/s
      flip: 4 + r.nextDouble() * 8, // tumble speed
      size: Size(6 + r.nextDouble() * 6, 9 + r.nextDouble() * 8),
      round: r.nextDouble() < 0.18,
      color: color,
      phase: r.nextDouble() * math.pi * 2,
    );
  }

  final bool fromLeft, round;
  final double angle, speed, spin, flip, phase;
  final Size size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.anim, this.pieces) : super(repaint: anim);

  final Animation<double> anim;
  final List<_Piece> pieces;

  static const gravity = 1100.0; // px/s²
  static const drag = 1.6; // per second

  @override
  void paint(Canvas canvas, Size size) {
    final v = anim.value;
    if (v == 0 || v == 1) return;
    final t = v * 3.2; // seconds
    // Velocity decays with drag; position integrates the decay (closed form).
    final decay = (1 - math.exp(-drag * t)) / drag;
    final fade = v < 0.75 ? 1.0 : (1 - (v - 0.75) / 0.25);
    final paint = Paint();
    for (final p in pieces) {
      final dir = p.fromLeft ? 1.0 : -1.0;
      final vx = math.cos(p.angle) * p.speed * dir;
      final vy = -math.sin(p.angle) * p.speed;
      // Gravity pulls against the drag-limited fall (terminal-ish speed).
      final x0 = p.fromLeft ? -8.0 : size.width + 8;
      final y0 = size.height * 0.72;
      final sway = 14 * math.sin(p.phase + t * 3);
      final x = x0 + vx * decay + sway;
      final y = y0 + vy * decay + 0.5 * gravity * t * t * 0.45;
      if (y > size.height + 40) continue;
      paint.color = p.color.withValues(alpha: p.color.a * fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.phase + p.spin * t);
      // Paper tumbling: squash one axis back and forth.
      canvas.scale(1, math.cos(p.phase + p.flip * t));
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size.width * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size.width,
              height: p.size.height,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.pieces != pieces;
}
