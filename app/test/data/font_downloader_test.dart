import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/fonts/font_downloader.dart';
import 'package:tadabr/data/fonts/script_fonts.dart';

ScriptFont _fontFor(Uint8List bytes, {String? hash}) => ScriptFont(
  id: 'test',
  name: 'Test',
  description: '',
  credit: '',
  availability: ScriptAvailability.available,
  files: [
    ScriptFontFile(
      family: 'TestFamily',
      url: Uri.parse('https://example.invalid/font.ttf'),
      sha256: hash ?? sha256.convert(bytes).toString(),
      sizeBytes: bytes.length,
    ),
  ],
);

void main() {
  late Directory dir;
  final bytes = Uint8List.fromList(List.generate(1000, (i) => i % 251));

  setUp(() => dir = Directory.systemTemp.createTempSync('fonts'));
  tearDown(() => dir.deleteSync(recursive: true));

  test(
    'downloads once, verifies, registers, and works offline afterwards',
    () async {
      var fetches = 0;
      final registered = <String>[];
      final progress = <double>[];
      final font = _fontFor(bytes);
      FontDownloader make() => FontDownloader(
        directory: dir,
        fetch: (url, onProgress) async {
          fetches++;
          onProgress(500);
          return bytes;
        },
        register: (family, data) async => registered.add(family),
      );

      final first = make();
      expect(first.isDownloaded(font), isFalse);
      await first.ensure(font, onProgress: progress.add);
      expect(first.isDownloaded(font), isTrue);
      expect(progress.first, 0.5);
      expect(progress.last, 1.0);

      // A fresh start (new downloader) reuses the file without fetching.
      final second = make();
      await second.ensure(font);
      expect(fetches, 1);
      expect(registered, ['TestFamily', 'TestFamily']);
    },
  );

  test(
    'rejects a file whose checksum does not match, and keeps nothing',
    () async {
      final font = _fontFor(bytes, hash: '0' * 64);
      final downloader = FontDownloader(
        directory: dir,
        fetch: (url, onProgress) async => bytes,
        register: (family, data) async => fail('must not register a bad font'),
      );
      await expectLater(
        downloader.ensure(font),
        throwsA(isA<FontIntegrityError>()),
      );
      expect(downloader.isDownloaded(font), isFalse);
      expect(dir.listSync(), isEmpty);
    },
  );

  test('remove deletes the file', () async {
    final font = _fontFor(bytes);
    final downloader = FontDownloader(
      directory: dir,
      fetch: (url, onProgress) async => bytes,
      register: (family, data) async {},
    );
    await downloader.ensure(font);
    await downloader.remove(font);
    expect(downloader.isDownloaded(font), isFalse);
  });

  test('every script font is pinned and every downloadable one has a file', () {
    for (final font in scriptFonts) {
      if (font.availability == ScriptAvailability.unavailable) continue;
      expect(font.files, isNotEmpty, reason: font.id);
      for (final f in font.files) {
        expect(f.sha256, matches(RegExp(r'^[0-9a-f]{64}$')), reason: f.family);
        expect(f.url.scheme, 'https', reason: f.family);
        expect(f.sizeBytes, greaterThan(0));
      }
      expect(font.credit, isNotEmpty);
    }
  });
}
