import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'font_downloader.dart';
import 'script_fonts.dart';

/// Where downloaded script fonts live. Overridden in tests.
final fontDirectoryProvider = FutureProvider<Directory>((ref) async {
  final support = await getApplicationSupportDirectory();
  return Directory('${support.path}/script_fonts');
});

final fontDownloaderProvider = FutureProvider<FontDownloader>((ref) async {
  return FontDownloader(
    directory: await ref.watch(fontDirectoryProvider.future),
  );
});

sealed class ScriptFontState {
  const ScriptFontState();
}

class FontNotDownloaded extends ScriptFontState {
  const FontNotDownloaded();
}

class FontDownloading extends ScriptFontState {
  const FontDownloading(this.progress);
  final double progress;
}

class FontReady extends ScriptFontState {
  const FontReady();
}

class FontFailed extends ScriptFontState {
  const FontFailed(this.message);
  final String message;
}

/// Download state of one script font, keyed by [ScriptFont.id].
final scriptFontProvider =
    AsyncNotifierProvider.family<ScriptFontNotifier, ScriptFontState, String>(
      ScriptFontNotifier.new,
    );

class ScriptFontNotifier extends AsyncNotifier<ScriptFontState> {
  ScriptFontNotifier(this.id);

  final String id;

  ScriptFont get _font => scriptFonts.firstWhere((f) => f.id == id);

  @override
  Future<ScriptFontState> build() async {
    final downloader = await ref.watch(fontDownloaderProvider.future);
    if (!downloader.isDownloaded(_font)) return const FontNotDownloaded();
    await downloader.ensure(_font); // already on disk: just registers it
    return const FontReady();
  }

  Future<void> download() async {
    final downloader = await ref.read(fontDownloaderProvider.future);
    state = const AsyncData(FontDownloading(0));
    try {
      await downloader.ensure(
        _font,
        onProgress: (p) => state = AsyncData(FontDownloading(p)),
      );
      state = const AsyncData(FontReady());
    } on Object catch (e) {
      state = AsyncData(
        FontFailed(e is SocketException ? 'No connection. Try again.' : '$e'),
      );
    }
  }

  Future<void> remove() async {
    final downloader = await ref.read(fontDownloaderProvider.future);
    await downloader.remove(_font);
    state = const AsyncData(FontNotDownloaded());
  }
}
