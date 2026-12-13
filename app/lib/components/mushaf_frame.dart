import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The illuminated (tazhib) frame around a mushaf page: an original image
/// generated for Tadabr (Figma AI, 24 Nov 2026) and prepared by
/// `tool/frame/prepare_frame.py`, with its opening and outer paper cut away,
/// so the reading area keeps the reader's own background.
abstract final class MushafFrame {
  static const asset = 'assets/quran/frame_tazhib.webp';

  /// The opening in the image, as fractions (left, top, right, bottom).
  static const opening = (0.1895, 0.1686, 0.8105, 0.8249);

  /// The gold cartouches above and below the opening (centre, width, height
  /// as fractions of the image): the surah and juz go in the top one, the
  /// page number in the bottom one, as in a printed mushaf.
  static const topCartouche = (0.5, 0.1159, 0.153, 0.0859);
  static const bottomCartouche = (0.5, 0.8776, 0.152, 0.0872);

  /// The surah title panel: deep red florals with a cream lobed cartouche for
  /// the name (original, generated with Figma AI on 24 Nov 2026).
  static const banner = 'assets/quran/surah_banner.webp';

  /// Panel size in pixels, and the safe area for the name inside the
  /// cartouche (centre, width and height) as fractions of it.
  static const bannerSize = Size(1844, 397);
  static const cartoucheCentre = Offset(0.5, 0.5);
  static const cartoucheWidth = 0.36, cartoucheHeight = 0.5;
}

final mushafFrameImageProvider = FutureProvider<ui.Image>((ref) async {
  final data = await rootBundle.load(MushafFrame.asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  ref.onDispose(image.dispose);
  return image;
});

/// Paints the frame around its box: the image's opening lines up with the box
/// (plus [gap]), so the box's content keeps its size and position. The rest of
/// the frame reaches out past the box, and the screen clips it at its edges.
class MushafFramePainter extends CustomPainter {
  MushafFramePainter({
    required this.image,
    this.gap = 5,
    this.title = '',
    this.subtitle = '',
    this.pageNumber = '',
  });

  final ui.Image image;
  final double gap;

  /// Written in the cartouches: the surah (title) and juz (subtitle) at the
  /// top, the page number at the bottom.
  final String title, subtitle, pageNumber;

  static const _ink = Color(0xFF3A2410);

  @override
  void paint(Canvas canvas, Size size) {
    final (l, t, r, b) = MushafFrame.opening;
    final iw = image.width.toDouble(), ih = image.height.toDouble();
    final target = (Offset.zero & size).inflate(gap);
    // One scale for both axes (no stretching): fit the opening's width.
    final s = target.width / ((r - l) * iw);
    final openingCentreY = (t + b) / 2 * ih;
    final dst = Rect.fromLTWH(
      target.left - l * iw * s,
      target.center.dy - openingCentreY * s,
      iw * s,
      ih * s,
    );
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, iw, ih),
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    Rect cartouche((double, double, double, double) c) => Rect.fromCenter(
      center: Offset(dst.left + c.$1 * dst.width, dst.top + c.$2 * dst.height),
      width: c.$3 * dst.width * 0.78,
      height: c.$4 * dst.height * 0.72,
    );
    final top = cartouche(MushafFrame.topCartouche);
    _write(canvas, [
      (title, 1.0),
      if (subtitle.isNotEmpty) (subtitle, 0.62),
    ], top);
    _write(canvas, [(pageNumber, 1.0)], cartouche(MushafFrame.bottomCartouche));
  }

  /// Lines of Arabic centred in [box], scaled down together to fit.
  void _write(Canvas canvas, List<(String, double)> lines, Rect box) {
    final painters = [
      for (final (text, size) in lines)
        if (text.isNotEmpty)
          TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                fontFamily: 'Scheherazade New',
                fontSize: 40 * size,
                height: 1.15,
                color: _ink,
              ),
            ),
            textDirection: TextDirection.rtl,
          )..layout(),
    ];
    if (painters.isEmpty) return;
    final w = painters.map((p) => p.width).reduce(math.max);
    final h = painters.fold<double>(0, (a, p) => a + p.height);
    final k = math.min(box.width / w, box.height / h);
    canvas.save();
    canvas.translate(box.center.dx, box.center.dy - h * k / 2);
    canvas.scale(k);
    var y = 0.0;
    for (final p in painters) {
      p.paint(canvas, Offset(-p.width / 2, y));
      y += p.height;
      p.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MushafFramePainter old) =>
      old.image != image ||
      old.gap != gap ||
      old.title != title ||
      old.subtitle != subtitle ||
      old.pageNumber != pageNumber;
}
