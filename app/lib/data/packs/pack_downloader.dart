import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'pack_manifest.dart';

/// Thrown when a download can't complete; the message is for logs, not UI.
class PackDownloadException implements Exception {
  PackDownloadException(this.message);
  final String message;
  @override
  String toString() => 'PackDownloadException: $message';
}

/// Downloads catalog packs into [directory]:
/// - resumes a partial `<file>.part` with an HTTP Range request;
/// - checks the SHA-256 from the manifest before activating;
/// - replaces the live file atomically (rename), so a reader never sees a
///   half-written pack;
/// - records what is installed in `installed.json`, so an installed pack keeps
///   working offline.
class PackDownloader {
  PackDownloader({
    required this.baseUrl,
    required this.directory,
    HttpClient? client,
  }) : _client = client ?? HttpClient();

  /// Where `manifest.json` and the pack files are served, ending in `/`.
  final Uri baseUrl;
  final Directory directory;
  final HttpClient _client;

  File _installedFile() => File('${directory.path}/installed.json');
  File fileFor(PackFile p) => File('${directory.path}/${p.file}');

  /// Fetches the current manifest from the host.
  Future<PackManifest> fetchManifest() async {
    final req = await _client.getUrl(baseUrl.resolve('manifest.json'));
    final res = await req.close();
    if (res.statusCode != HttpStatus.ok) {
      await res.drain<void>();
      throw PackDownloadException('manifest: HTTP ${res.statusCode}');
    }
    final body = await res.transform(utf8.decoder).join();
    return PackManifest.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }

  /// The installed copy of pack [id], if its file is still there.
  Future<PackFile?> installed(String id) async {
    final f = _installedFile();
    if (!await f.exists()) return null;
    try {
      final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      final e = j[id] as Map<String, dynamic>?;
      if (e == null) return null;
      final p = PackFile.fromJson(e, id: id);
      return await fileFor(p).exists() ? p : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _markInstalled(PackFile p) async {
    final f = _installedFile();
    Map<String, dynamic> j = {};
    if (await f.exists()) {
      try {
        j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      } on FormatException {
        j = {};
      }
    }
    j[p.id] = p.toJson();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(j));
    await tmp.rename(f.path);
  }

  /// Downloads [p] (resuming if a partial file exists), verifies it and
  /// activates it. [onProgress] gets (bytes so far, total bytes).
  Future<File> download(
    PackFile p, {
    void Function(int received, int total)? onProgress,
  }) async {
    await directory.create(recursive: true);
    final part = File('${fileFor(p).path}.part');
    var have = await part.exists() ? await part.length() : 0;
    if (have > p.sizeBytes) {
      await part.delete();
      have = 0;
    }
    if (have < p.sizeBytes) {
      final req = await _client.getUrl(baseUrl.resolve(p.file));
      if (have > 0) req.headers.set(HttpHeaders.rangeHeader, 'bytes=$have-');
      final res = await req.close();
      if (res.statusCode == HttpStatus.ok) {
        have = 0; // server ignored the range: start over
      } else if (res.statusCode != HttpStatus.partialContent) {
        await res.drain<void>();
        throw PackDownloadException('${p.file}: HTTP ${res.statusCode}');
      }
      final sink = part.openWrite(
        mode: have == 0 ? FileMode.write : FileMode.append,
      );
      try {
        onProgress?.call(have, p.sizeBytes);
        await for (final chunk in res) {
          sink.add(chunk);
          have += chunk.length;
          onProgress?.call(have, p.sizeBytes);
        }
      } finally {
        await sink.close();
      }
    }
    final digest = await sha256.bind(part.openRead()).first;
    if (digest.toString() != p.sha256) {
      await part.delete();
      throw PackDownloadException('${p.file}: checksum mismatch');
    }
    final live = await part.rename(fileFor(p).path);
    await _markInstalled(p);
    return live;
  }

  void close() => _client.close(force: true);
}
