import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'pack_downloader.dart';
import 'pack_manifest.dart';

/// Where packs are served from: the pack host (S3 behind CloudFront, published
/// with `catalog/publish_packs.sh`). To test packs before publishing, serve
/// `catalog/dist` from the laptop and pass
/// `--dart-define=PACK_BASE_URL=http://127.0.0.1:8787/` (debug builds allow
/// that plain-HTTP address; add `adb -s emulator-5554 reverse tcp:8787 tcp:8787`).
const packBaseUrl = String.fromEnvironment(
  'PACK_BASE_URL',
  defaultValue: 'https://d3q9kojyruzfhx.cloudfront.net/packs/',
);

final packDownloaderProvider = FutureProvider<PackDownloader>((ref) async {
  final support = await getApplicationSupportDirectory();
  final d = PackDownloader(
    baseUrl: Uri.parse(packBaseUrl),
    directory: Directory('${support.path}/packs'),
  );
  ref.onDispose(d.close);
  return d;
});

sealed class PackState {
  const PackState();
}

class PackChecking extends PackState {
  const PackChecking();
}

class PackDownloading extends PackState {
  const PackDownloading(this.received, this.total);
  final int received, total;
  double get fraction => total == 0 ? 0 : received / total;
}

class PackReady extends PackState {
  const PackReady(this.file);
  final File file;
}

class PackFailed extends PackState {
  const PackFailed(this.reason);

  /// For logs only; the UI just offers to try again.
  final String reason;
}

/// The state of one pack (`quran`, or an extra like `ibn-kathir-en`). An
/// installed pack is used as is, even offline; otherwise it downloads as soon
/// as something watches it.
class PackNotifier extends Notifier<PackState> {
  PackNotifier(this.id);
  final String id;

  @override
  PackState build() {
    Future.microtask(_run);
    return const PackChecking();
  }

  Future<void> retry() {
    state = const PackChecking();
    return _run();
  }

  Future<void> _run() async {
    try {
      final d = await ref.read(packDownloaderProvider.future);
      final installed = await d.installed(id);
      if (installed != null) {
        if (ref.mounted) state = PackReady(d.fileFor(installed));
        unawaited(_update(d, installed));
        return;
      }
      if (packBaseUrl.isEmpty) throw PackDownloadException('no pack host set');
      final manifest = await d.fetchManifest();
      final p = manifest.files[id];
      if (p == null) throw PackDownloadException('$id not in manifest');
      final file = await d.download(
        p,
        onProgress: (got, total) {
          if (ref.mounted) state = PackDownloading(got, total);
        },
      );
      if (ref.mounted) state = PackReady(file);
    } on Object catch (e) {
      if (ref.mounted) state = PackFailed('$e');
    }
  }

  /// Offline-first: keep using the installed pack; if the host has a newer one
  /// (different checksum), download it in the background and switch to it.
  Future<void> _update(PackDownloader d, PackFile installed) async {
    if (packBaseUrl.isEmpty) return;
    try {
      final latest = (await d.fetchManifest()).files[id];
      if (latest == null || latest.sha256 == installed.sha256) return;
      final file = await d.download(latest);
      if (ref.mounted) state = PackReady(file);
    } on Object {
      // Offline or the host is down: the installed pack keeps working.
    }
  }
}

final packProvider = NotifierProvider.family<PackNotifier, PackState, String>(
  PackNotifier.new,
);
