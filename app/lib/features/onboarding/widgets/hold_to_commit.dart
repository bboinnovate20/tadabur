import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens.g.dart';
import '../../../design_system/tokens_ext.dart';

/// "Spec · Hold to commit (water)" in Figma:
/// - holding fills purple water from the bottom in 1.6 s (ease-in);
/// - letting go early drains it in 0.4 s, nothing lost;
/// - light haptic ticks while filling, one success haptic when full;
/// - content the water reaches turns light ([builder] gets `onWater: true`);
/// - reduced motion: no wave, a flat fill.
/// Not done yet: tilting the surface with the gyroscope (needs a sensor package).
class HoldToCommitScene extends StatefulWidget {
  const HoldToCommitScene({
    super.key,
    required this.builder,
    required this.onCommitted,
  });

  /// Builds the page content. Called twice: normal, and light for the part under water.
  /// The [button] is the hold button to place in the content.
  final Widget Function(
    BuildContext context, {
    required bool onWater,
    required bool holding,
    required Widget button,
  })
  builder;
  final VoidCallback onCommitted;

  @override
  State<HoldToCommitScene> createState() => _HoldToCommitSceneState();
}

class _HoldToCommitSceneState extends State<HoldToCommitScene>
    with TickerProviderStateMixin {
  late final fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
    reverseDuration: const Duration(milliseconds: 400),
  )..addStatusListener(_onStatus);
  late final wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final _surface = _WaterSurface(fill: fill, wave: wave);
  double _lastTick = 0;
  bool _done = false;

  /// Water is on screen (from the first press until it has drained).
  bool _active = false;

  /// The finger is down (drives "Keep holding…").
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    fill.addListener(_tick);
  }

  void _tick() {
    if (fill.status == AnimationStatus.forward &&
        fill.value - _lastTick >= 0.125) {
      _lastTick = fill.value;
      HapticFeedback.selectionClick();
    }
  }

  void _onStatus(AnimationStatus s) {
    if (s == AnimationStatus.dismissed) {
      wave.stop();
      if (mounted) setState(() => _active = false);
    }
    if (s == AnimationStatus.completed && !_done) {
      _done = true;
      HapticFeedback.mediumImpact();
      wave.stop();
      widget.onCommitted();
    }
  }

  void _press() {
    if (_done) return;
    _lastTick = fill.value;
    // The surface only moves while there is water to see.
    if (!MediaQuery.disableAnimationsOf(context) && !wave.isAnimating) {
      wave.repeat();
    }
    setState(() {
      _active = true;
      _holding = true;
    });
    fill.animateTo(1, curve: Curves.easeIn);
  }

  void _release() {
    if (_done || fill.isCompleted) return;
    setState(() => _holding = false);
    fill.animateBack(0, curve: Curves.easeOut);
  }

  /// Screen readers and switch access can't press and hold, so a plain
  /// activation commits straight away.
  void _commitNow() {
    if (_done) return;
    setState(() => _active = true);
    fill.value = 1;
  }

  @override
  void dispose() {
    _surface.dispose();
    fill.dispose();
    wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Built only when the state changes, never per frame: the clip and the
    // water painter listen to the animations directly, so the wave stays smooth.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final surface = _surface..flat = reduceMotion;
    final button = _HoldButton(
      progress: fill,
      onDown: _press,
      onUp: _release,
      onActivate: _commitNow,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.builder(
          context,
          onWater: false,
          holding: _holding,
          button: button,
        ),
        if (_active)
          IgnorePointer(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _WaterClipper(surface),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: _WaterPainter(context.tokens.color, surface),
                      ),
                    ),
                    widget.builder(
                      context,
                      onWater: true,
                      holding: _holding,
                      button: _HoldButton(progress: fill),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Geometry of the water: level from [fill], motion from [wave].
class _WaterSurface extends ChangeNotifier {
  _WaterSurface({required this.fill, required this.wave}) {
    fill.addListener(notifyListeners);
    wave.addListener(notifyListeners);
  }

  final Animation<double> fill, wave;

  /// Reduced motion: a flat surface, no wave.
  bool flat = false;

  static const maxAmplitude = 14.0;

  /// Calm when the fill starts and ends, liveliest in the middle.
  double get amplitude =>
      flat ? 0 : 4 + (maxAmplitude - 4) * math.sin(math.pi * fill.value);

  /// Top of the water at x. Two waves of different length and speed give an
  /// organic surface; [layer] 1 is the back wave (longer, slower, opposite way).
  double y(Size size, double x, {int layer = 0}) {
    final level = fill.value;
    final a = amplitude;
    final base = size.height - level * (size.height + 2 * maxAmplitude + 8);
    if (flat) return base;
    final t = 2 * math.pi * wave.value;
    final u = x / size.width;
    if (layer == 1) {
      return base - 8 + a * 0.8 * math.sin(2 * math.pi * u * 0.8 - t + 1.3);
    }
    return base +
        a *
            (0.7 * math.sin(2 * math.pi * u * 1.1 + t) +
                0.3 * math.sin(2 * math.pi * u * 2.3 - 1.6 * t + 0.6));
  }

  Path path(Size size, {int layer = 0}) {
    final p = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, y(size, 0, layer: layer));
    for (double x = 2; x <= size.width; x += 2) {
      p.lineTo(x, y(size, x, layer: layer));
    }
    return p
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  void dispose() {
    fill.removeListener(notifyListeners);
    wave.removeListener(notifyListeners);
    super.dispose();
  }
}

class _WaterClipper extends CustomClipper<Path> {
  _WaterClipper(this.surface) : super(reclip: surface);
  final _WaterSurface surface;

  /// Includes the back wave, which rides a little above the front one.
  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.union,
    surface.path(size),
    surface.path(size, layer: 1),
  );

  @override
  bool shouldReclip(_WaterClipper old) => old.surface != surface;
}

class _WaterPainter extends CustomPainter {
  _WaterPainter(this.c, this.surface) : super(repaint: surface);

  final TadabrColorTokens c;
  final _WaterSurface surface;

  @override
  void paint(Canvas canvas, Size size) {
    // Back wave: translucent accent, slightly above the front surface.
    canvas.drawPath(
      surface.path(size, layer: 1),
      Paint()..color = c.accent.withValues(alpha: 0.45),
    );
    // Front body: lighter near the surface, deep at the bottom.
    final top = surface.y(size, size.width / 2);
    final body = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color.lerp(c.accent, c.hero2, 0.35)!, c.hero2, c.hero1],
      stops: const [0, 0.35, 1],
    ).createShader(Rect.fromLTRB(0, top - 20, size.width, size.height));
    final front = surface.path(size);
    canvas.drawPath(front, Paint()..shader = body);
    if (!surface.flat) {
      // A soft highlight along the crest.
      final crest = Path()..moveTo(0, surface.y(size, 0));
      for (double x = 2; x <= size.width; x += 2) {
        crest.lineTo(x, surface.y(size, x));
      }
      canvas.drawPath(
        crest,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = c.onhero.withValues(alpha: 0.22),
      );
    }
  }

  @override
  bool shouldRepaint(_WaterPainter old) => old.surface != surface || old.c != c;
}

/// 112 ring: line-coloured track, gold progress from the top, and a plain
/// dark core.
class _HoldButton extends StatelessWidget {
  const _HoldButton({
    required this.progress,
    this.onDown,
    this.onUp,
    this.onActivate,
  });

  final Animation<double> progress;
  final VoidCallback? onDown, onUp, onActivate;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    final ring = SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: progress,
            builder: (context, _) => CustomPaint(
              size: const Size.square(112),
              painter: _RingPainter(
                track: c.line,
                fill: c.gold,
                core: c.hero1,
                value: progress.value,
              ),
            ),
          ),
        ],
      ),
    );
    if (onDown == null) return ring;
    return Semantics(
      button: true,
      onTap: onActivate,
      // Raw pointer events: a GestureDetector's long press would cancel its own tap and drain the water.
      child: Listener(
        key: const Key('holdToCommit'),
        onPointerDown: (_) => onDown!(),
        onPointerUp: (_) => onUp!(),
        onPointerCancel: (_) => onUp!(),
        child: ring,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.track,
    required this.fill,
    required this.core,
    required this.value,
  });

  final Color track, fill, core;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const r = 53.0, w = 6.0;
    canvas.drawCircle(center, 44, Paint()..color = core);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = w,
    );
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        Paint()
          ..color = fill
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.butt,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.track != track ||
      old.fill != fill ||
      old.core != core;
}
