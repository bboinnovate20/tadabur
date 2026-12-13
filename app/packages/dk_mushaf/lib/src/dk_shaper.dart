import 'dart:ffi';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../dk_mushaf_bindings_generated.dart' as native;

/// Asset key of the bundled DigitalKhatt font, as seen from an app.
const digitalKhattFontAsset =
    'packages/dk_mushaf/assets/fonts/digitalkhatt.otf';

/// One shaped glyph. Units are font units.
class ShapedGlyph {
  const ShapedGlyph(
    this.gid,
    this.xAdvance,
    this.xOffset,
    this.yOffset,
    this.left,
    this.right,
    this.rgba,
    this.cluster,
  );

  final int gid, xAdvance, xOffset, yOffset, cluster;

  /// Tatweel stretch on each side, as normalised variable-font coordinates.
  final double left, right;

  /// Tajweed colour as 0xRRGGBBAA; 0 means the default ink.
  final int rgba;
}

/// Shapes mushaf lines with DigitalKhatt's HarfBuzz fork.
///
/// The native engine holds one font for the whole process, so there is one
/// shaper: get it with [load] (app) or [fromFile] (tests).
class DkShaper {
  DkShaper._(this.upem);

  static DkShaper? _instance;
  static Future<DkShaper>? _loading;

  /// Loads the bundled font from the asset bundle once and returns the shaper.
  static Future<DkShaper> load() {
    if (_instance case final s?) return Future.value(s);
    return _loading ??= rootBundle.load(digitalKhattFontAsset).then((data) {
      final shaper = fromBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      _loading = null;
      return shaper;
    });
  }

  /// Loads a font from bytes. Replaces any font loaded before.
  static DkShaper fromBytes(Uint8List font) {
    final buf = malloc<Uint8>(font.length);
    try {
      buf.asTypedList(font.length).setAll(0, font);
      return _init(native.dk_init_memory(buf, font.length), 'memory');
    } finally {
      malloc.free(buf);
    }
  }

  /// Loads a font from a file path (desktop and tests). Replaces any font loaded before.
  static DkShaper fromFile(String path) {
    final p = path.toNativeUtf8();
    try {
      return _init(native.dk_init(p.cast()), path);
    } finally {
      malloc.free(p);
    }
  }

  static DkShaper _init(int upem, String source) {
    if (upem <= 0) {
      throw StateError('dk_mushaf: could not load font from $source');
    }
    return _instance = DkShaper._(upem);
  }

  /// Units per em of the loaded font.
  final int upem;

  static const _glyphCap = 4000;
  static const _floatCap = 200000;
  static final Pointer<native.DkGlyph> _glyphs = malloc<native.DkGlyph>(
    _glyphCap,
  );
  static final Pointer<Float> _floats = malloc<Float>(_floatCap);
  final Map<(int, double, double), ui.Path> _pathCache = {};

  /// Glyphs in visual left-to-right order, as HarfBuzz returns them for RTL
  /// text. [lineWidth] > 0 justifies the line to that width in font units.
  List<ShapedGlyph> shapeLine(
    String text, {
    int lineWidth = 0,
    bool tajweed = true,
  }) {
    _checkCurrent();
    final p = text.toNativeUtf8();
    final int n;
    try {
      n = native.dk_shape_line(
        p.cast(),
        lineWidth,
        tajweed ? 1 : 0,
        _glyphs,
        _glyphCap,
      );
    } finally {
      malloc.free(p);
    }
    if (n < 0) throw StateError('dk_mushaf: line needs ${-n} glyphs');
    return [
      for (var i = 0; i < n; i++)
        ShapedGlyph(
          _glyphs[i].gid,
          _glyphs[i].x_advance,
          _glyphs[i].x_offset,
          _glyphs[i].y_offset,
          _glyphs[i].left_tatweel,
          _glyphs[i].right_tatweel,
          _glyphs[i].rgba,
          _glyphs[i].cluster,
        ),
    ];
  }

  /// Glyph outline in font units (y up), with its tatweel stretch applied. Cached.
  ui.Path glyphPath(ShapedGlyph g) {
    _checkCurrent();
    return _pathCache.putIfAbsent((g.gid, g.left, g.right), () {
      final n = native.dk_glyph_path(
        g.gid,
        g.left,
        g.right,
        _floats,
        _floatCap,
      );
      if (n < 0) {
        throw StateError('dk_mushaf: glyph ${g.gid} outline too large');
      }
      final f = _floats.asTypedList(n);
      final path = ui.Path();
      for (var i = 0; i < n; i += 7) {
        switch (f[i].toInt()) {
          case 0:
            path.moveTo(f[i + 1], f[i + 2]);
          case 1:
            path.lineTo(f[i + 1], f[i + 2]);
          case 2:
            path.quadraticBezierTo(f[i + 1], f[i + 2], f[i + 3], f[i + 4]);
          case 3:
            path.cubicTo(
              f[i + 1],
              f[i + 2],
              f[i + 3],
              f[i + 4],
              f[i + 5],
              f[i + 6],
            );
          case 4:
            path.close();
        }
      }
      return path;
    });
  }

  void _checkCurrent() {
    if (!identical(_instance, this)) {
      throw StateError('dk_mushaf: another font was loaded after this shaper');
    }
  }
}
