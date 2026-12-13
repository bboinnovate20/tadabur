import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/packs/pack_downloader.dart';
import 'package:tadabr/data/packs/pack_manifest.dart';

/// A tiny pack host: serves manifest.json and one file, honouring Range.
Future<(HttpServer, List<String>)> _serve(List<int> body, {String? sha}) async {
  final log = <String>[];
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((req) async {
    final range = req.headers.value(HttpHeaders.rangeHeader);
    log.add('${req.uri.path} ${range ?? ''}'.trim());
    if (req.uri.path == '/manifest.json') {
      req.response.write(
        jsonEncode({
          'pack_version': 't',
          'pack': {
            'file': 'p.sqlite',
            'sha256': sha ?? '${sha256.convert(body)}',
            'size_bytes': body.length,
          },
          'extras': <Object>[],
        }),
      );
    } else if (range != null) {
      final from = int.parse(range.substring(6, range.length - 1));
      req.response
        ..statusCode = HttpStatus.partialContent
        ..add(body.sublist(from));
    } else {
      req.response.add(body);
    }
    await req.response.close();
  });
  return (server, log);
}

void main() {
  final body = List<int>.generate(50000, (i) => i % 251);
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('packs'));
  tearDown(() => dir.delete(recursive: true));

  PackDownloader downloader(HttpServer s) => PackDownloader(
    baseUrl: Uri.parse('http://127.0.0.1:${s.port}/'),
    directory: dir,
  );

  test('downloads with progress, verifies and records the pack', () async {
    final (server, _) = await _serve(body);
    addTearDown(server.close);
    final d = downloader(server);
    final manifest = await d.fetchManifest();
    final p = manifest.files[PackManifest.quranId]!;
    var last = 0;
    final file = await d.download(p, onProgress: (got, total) => last = got);
    expect(last, body.length);
    expect(await file.readAsBytes(), body);
    expect((await d.installed('quran'))?.sha256, p.sha256);
    expect(File('${file.path}.part').existsSync(), isFalse);
  });

  test('resumes a partial download with a Range request', () async {
    final (server, log) = await _serve(body);
    addTearDown(server.close);
    final d = downloader(server);
    final p = (await d.fetchManifest()).files['quran']!;
    await File('${dir.path}/p.sqlite.part')
        .writeAsBytes(body.sublist(0, 20000));
    final file = await d.download(p);
    expect(await file.readAsBytes(), body);
    expect(log, contains('/p.sqlite bytes=20000-'));
  });

  test('rejects a file whose checksum does not match', () async {
    final (server, _) = await _serve(body, sha: '0' * 64);
    addTearDown(server.close);
    final d = downloader(server);
    final p = (await d.fetchManifest()).files['quran']!;
    await expectLater(d.download(p), throwsA(isA<PackDownloadException>()));
    expect(File('${dir.path}/p.sqlite').existsSync(), isFalse);
    expect(await d.installed('quran'), isNull);
  });
}
