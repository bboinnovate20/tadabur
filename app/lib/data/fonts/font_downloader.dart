import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import 'script_fonts.dart';

/// Fetches [url], reporting received bytes. Swappable in tests.
typedef Fetch = Future<Uint8List> Function(
  Uri url,
  void Function(int received) onProgress,
);

/// Registers font bytes with the engine. Swappable in tests.
typedef RegisterFont = Future<void> Function(String family, Uint8List bytes);

class FontIntegrityError implements Exception {
  FontIntegrityError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Downloads script fonts into [directory], checks their hash, and registers
/// them with Flutter. Files already on disk are reused (offline after the
/// first download).
class FontDownloader {
  FontDownloader({
    required this.directory,
    Fetch? fetch,
    RegisterFont? register,
  }) : _fetch = fetch ?? _httpFetch,
       _register = register ?? _loadFont;

  final Directory directory;
  final Fetch _fetch;
  final RegisterFont _register;
  final _registered = <String>{};

  File _fileFor(ScriptFontFile f) => File('${directory.path}/${f.sha256}.ttf');

  /// True when every file of [font] is on disk.
  bool isDownloaded(ScriptFont font) =>
      font.files.isNotEmpty &&
      font.files.every((f) => _fileFor(f).existsSync());

  /// Downloads missing files, verifies them, and registers every family.
  /// [onProgress] receives 0..1 across all files.
  Future<void> ensure(
    ScriptFont font, {
    void Function(double)? onProgress,
  }) async {
    final total = font.sizeBytes;
    var done = 0;
    for (final f in font.files) {
      final file = _fileFor(f);
      Uint8List bytes;
      if (file.existsSync()) {
        bytes = await file.readAsBytes();
      } else {
        bytes = await _fetch(
          f.url,
          (received) => onProgress?.call((done + received) / total),
        );
        _verify(f, bytes);
        await directory.create(recursive: true);
        final tmp = File('${file.path}.part');
        await tmp.writeAsBytes(bytes, flush: true);
        await tmp.rename(file.path);
      }
      done += f.sizeBytes;
      onProgress?.call(done / total);
      if (_registered.add(f.family)) {
        await _register(f.family, bytes);
      }
    }
  }

  /// Deletes the files of [font] from disk. Registered families stay usable
  /// until the app restarts (Flutter cannot unload fonts).
  Future<void> remove(ScriptFont font) async {
    for (final f in font.files) {
      final file = _fileFor(f);
      if (file.existsSync()) await file.delete();
    }
  }

  static void _verify(ScriptFontFile f, Uint8List bytes) {
    if (bytes.length != f.sizeBytes) {
      throw FontIntegrityError(
        '${f.family}: expected ${f.sizeBytes} bytes, got ${bytes.length}',
      );
    }
    final hash = sha256.convert(bytes).toString();
    if (hash != f.sha256) {
      throw FontIntegrityError('${f.family}: checksum mismatch');
    }
  }

  static Future<Uint8List> _httpFetch(
    Uri url,
    void Function(int) onProgress,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final response = await (await client.getUrl(url)).close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}', uri: url);
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
        onProgress(builder.length);
      }
      return builder.takeBytes();
    } finally {
      client.close();
    }
  }

  static Future<void> _loadFont(String family, Uint8List bytes) async {
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}
