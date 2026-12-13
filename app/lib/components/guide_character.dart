import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Tadabr's guide: a friendly young man in a white kufi with a gold band, a
/// short dark beard and a purple thobe. Drawn in code (original artwork, no
/// image asset) so he can blink, bob and talk.
class GuideCharacter extends StatefulWidget {
  const GuideCharacter({super.key, this.size = 96, this.talking = false});

  final double size;

  /// Moves the mouth, as while the guide is speaking.
  final bool talking;

  @override
  State<GuideCharacter> createState() => _GuideCharacterState();
}

class _GuideCharacterState extends State<GuideCharacter>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _t = ValueNotifier<double>(0);
  double _talk = 0;

  /// Time (s) the ticker started from, and when to rest: he stays lively while
  /// talking and for a few seconds after, then holds still (no endless frames).
  double _base = 0, _restAt = 6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wake();
  }

  @override
  void didUpdateWidget(GuideCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.talking != widget.talking) _wake();
  }

  void _wake() {
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_ticker.isActive) _ticker.stop();
      return;
    }
    if (!_ticker.isActive) {
      _base = _t.value;
      _ticker.start();
    }
    _restAt = double.infinity;
  }

  void _tick(Duration elapsed) {
    final s = _base + elapsed.inMicroseconds / 1e6;
    // Ease the mouth towards talking or resting.
    _talk += ((widget.talking ? 1.0 : 0.0) - _talk) * 0.18;
    if (!widget.talking && _restAt == double.infinity) _restAt = s + 6;
    _t.value = s;
    if (s >= _restAt && _talk < 0.01) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: ValueListenableBuilder<double>(
          valueListenable: _t,
          builder: (_, s, _) {
            // Gentle bob and sway; a blink every ~3.4 s; mouth syllables.
            final bob = still ? 0.0 : math.sin(s * 2.1) * 0.018;
            final sway = still ? 0.0 : math.sin(s * 1.3) * 0.025;
            final phase = s % 3.4;
            final blink = still || phase > 0.16
                ? 0.0
                : math.sin(phase / 0.16 * math.pi);
            final mouth = still
                ? 0.0
                : _talk * (0.35 + 0.65 * (0.5 + 0.5 * math.sin(s * 17)).abs());
            return Transform.translate(
              offset: Offset(0, bob * widget.size),
              child: Transform.rotate(
                angle: sway,
                alignment: const Alignment(0, 0.8),
                child: CustomPaint(
                  painter: _GuidePainter(blink: blink, mouth: mouth),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter({required this.blink, required this.mouth});

  /// 0 = eyes open, 1 = closed.
  final double blink;

  /// 0 = resting smile, 1 = wide open (speaking).
  final double mouth;

  static const _skinLight = Color(0xFFF4C9A3);
  static const _skin = Color(0xFFDDA077);
  static const _skinShade = Color(0xFFC07F55);
  static const _hair = Color(0xFF2B2530);
  static const _thobe = Color(0xFF5B4BB4);
  static const _thobeDark = Color(0xFF3B2E86);
  static const _gold = Color(0xFFD4AE52);
  static const _goldInk = Color(0xFF8A6A1E);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 200;
    canvas.scale(k);
    Paint fill(Color c) => Paint()..color = c;
    Paint grad(Rect r, List<Color> cs) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: cs,
      ).createShader(r);

    // Soft ground shadow.
    canvas.drawOval(
      const Rect.fromLTWH(34, 186, 132, 16),
      Paint()
        ..color = const Color(0x22000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Thobe: shoulders and chest.
    final body = Path()
      ..moveTo(24, 200)
      ..cubicTo(24, 168, 44, 150, 78, 146)
      ..lineTo(122, 146)
      ..cubicTo(156, 150, 176, 168, 176, 200)
      ..close();
    canvas.drawPath(
      body,
      grad(const Rect.fromLTWH(24, 146, 152, 54), [_thobe, _thobeDark]),
    );
    // Light on the left shoulder.
    canvas.drawPath(
      Path()
        ..moveTo(36, 176)
        ..cubicTo(44, 160, 60, 152, 78, 150)
        ..lineTo(70, 160)
        ..cubicTo(56, 164, 46, 170, 42, 182)
        ..close(),
      fill(const Color(0x33FFFFFF)),
    );

    // Neck with the shadow of the chin.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(86, 124, 28, 28),
        const Radius.circular(8),
      ),
      grad(const Rect.fromLTWH(86, 124, 28, 28), [_skinShade, _skin]),
    );

    // Stand collar and placket with two gold buttons.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(78, 142, 44, 12),
        const Radius.circular(6),
      ),
      grad(const Rect.fromLTWH(78, 142, 44, 12), [_thobe, _thobeDark]),
    );
    canvas.drawRect(
      const Rect.fromLTWH(98, 152, 4, 48),
      fill(const Color(0x40000000)),
    );
    for (final y in [164.0, 180.0]) {
      canvas.drawCircle(Offset(100, y), 3, fill(_gold));
      canvas.drawCircle(
        Offset(99.2, y - 0.8),
        1,
        fill(const Color(0xAAFFFFFF)),
      );
    }

    // Ears.
    for (final x in [53.0, 147.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 98), width: 20, height: 28),
        fill(_skin),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + (x < 100 ? 2 : -2), 98),
          width: 9,
          height: 16,
        ),
        fill(_skinShade.withValues(alpha: 0.55)),
      );
    }

    // Face.
    const face = Rect.fromLTWH(55, 46, 90, 100);
    canvas.drawOval(
      face,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.35),
          radius: 0.95,
          colors: [_skinLight, _skin, _skinShade],
          stops: [0, 0.65, 1],
        ).createShader(face),
    );

    // Cheeks.
    for (final x in [72.0, 128.0]) {
      canvas.drawCircle(
        Offset(x, 106),
        9,
        Paint()
          ..color = const Color(0x40F08A8A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    // Beard along the jaw, with a short goatee; the cheeks stay clear.
    final beard = Path()
      ..moveTo(58, 102)
      ..cubicTo(59, 132, 79, 150, 100, 152)
      ..cubicTo(121, 150, 141, 132, 142, 102)
      ..cubicTo(138, 120, 127, 131, 113, 132)
      ..quadraticBezierTo(100, 136, 87, 132)
      ..cubicTo(73, 131, 62, 120, 58, 102)
      ..close();
    canvas.drawPath(
      beard,
      grad(const Rect.fromLTWH(57, 100, 86, 52), [
        const Color(0xFF3A333F),
        _hair,
      ]),
    );
    canvas.drawPath(
      Path()
        ..moveTo(93, 135)
        ..quadraticBezierTo(100, 151, 107, 135)
        ..close(),
      fill(_hair),
    );

    // Mouth: a smile, slightly open with teeth, that opens as he speaks.
    final open = 4.5 + mouth * 8;
    final mouthPath = Path()
      ..moveTo(84, 115)
      ..quadraticBezierTo(100, 119, 116, 115)
      ..quadraticBezierTo(110, 121 + open, 100, 122 + open)
      ..quadraticBezierTo(90, 121 + open, 84, 115)
      ..close();
    canvas.drawPath(mouthPath, fill(const Color(0xFF5A2238)));
    canvas.save();
    canvas.clipPath(mouthPath);
    canvas.drawRect(const Rect.fromLTWH(84, 114, 32, 4.2), fill(Colors.white));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(100, 123 + open), width: 18, height: 9),
      fill(const Color(0xFFE0707F)),
    );
    canvas.restore();
    // Smile creases at the corners.
    final crease = Paint()
      ..color = _skinShade
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(78, 109, 8, 9),
      math.pi * 0.55,
      math.pi * 0.7,
      false,
      crease,
    );
    canvas.drawArc(
      const Rect.fromLTWH(114, 109, 8, 9),
      math.pi * 1.75,
      math.pi * 0.7,
      false,
      crease,
    );

    // Moustache.
    canvas.drawPath(
      Path()
        ..moveTo(85, 112)
        ..quadraticBezierTo(92, 106, 100, 109)
        ..quadraticBezierTo(108, 106, 115, 112)
        ..quadraticBezierTo(108, 110, 100, 112)
        ..quadraticBezierTo(92, 110, 85, 112)
        ..close(),
      fill(_hair),
    );

    // Nose.
    canvas.drawOval(
      const Rect.fromLTWH(93, 94, 14, 11),
      fill(_skinShade.withValues(alpha: 0.75)),
    );
    canvas.drawCircle(const Offset(98, 97), 2, fill(const Color(0x66FFFFFF)));

    // Eyes (blink squashes them to a line).
    for (final x in [81.0, 119.0]) {
      final h = 20 * (1 - blink * 0.92);
      final eye = Rect.fromCenter(center: Offset(x, 84), width: 18, height: h);
      canvas.drawOval(eye, fill(Colors.white));
      if (blink < 0.6) {
        canvas.save();
        canvas.clipPath(Path()..addOval(eye));
        canvas.drawCircle(
          Offset(x + 1, 85),
          6.5,
          fill(const Color(0xFF6B3E22)),
        );
        canvas.drawCircle(
          Offset(x + 1, 85),
          3.3,
          fill(const Color(0xFF1B120C)),
        );
        canvas.drawCircle(Offset(x - 1.5, 82), 2, fill(Colors.white));
        canvas.restore();
      }
      canvas.drawArc(
        eye.inflate(0.5),
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        Paint()
          ..color = _skinShade
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Happy lower lids.
    for (final x in [81.0, 119.0]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, 92), width: 16, height: 8),
        math.pi * 0.15,
        math.pi * 0.7,
        false,
        Paint()
          ..color = _skinShade.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round,
      );
    }

    // Eyebrows, raised a little: curious.
    final brow = Paint()
      ..color = _hair
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(71, 73)
        ..quadraticBezierTo(80, 67, 90, 71),
      brow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(110, 71)
        ..quadraticBezierTo(120, 67, 129, 73),
      brow,
    );

    // Kufi: white dome with a gold embroidered band.
    final dome = Path()
      ..moveTo(54, 60)
      ..cubicTo(55, 20, 145, 20, 146, 60)
      ..close();
    canvas.drawPath(
      dome,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.5),
          radius: 1.1,
          colors: [Color(0xFFFFFFFF), Color(0xFFE6E2F4), Color(0xFFC9C3DE)],
          stops: [0, 0.6, 1],
        ).createShader(const Rect.fromLTWH(54, 30, 92, 30)),
    );
    final band = Path()
      ..moveTo(52, 57)
      ..quadraticBezierTo(100, 47, 148, 57)
      ..lineTo(148, 67)
      ..quadraticBezierTo(100, 58, 52, 67)
      ..close();
    canvas.drawPath(
      band,
      grad(const Rect.fromLTWH(52, 47, 96, 20), [
        _gold,
        const Color(0xFFB88E34),
      ]),
    );
    // Embroidery: small diamonds along the band.
    for (var i = 0; i < 9; i++) {
      final x = 60.0 + i * 10;
      final y = 62 - math.sin((x - 52) / 96 * math.pi) * 4.6;
      canvas.drawPath(
        Path()
          ..moveTo(x, y - 3)
          ..lineTo(x + 3, y)
          ..lineTo(x, y + 3)
          ..lineTo(x - 3, y)
          ..close(),
        fill(_goldInk),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(55, 58.5)
        ..quadraticBezierTo(100, 49, 145, 58.5),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      old.blink != blink || old.mouth != mouth;
}
