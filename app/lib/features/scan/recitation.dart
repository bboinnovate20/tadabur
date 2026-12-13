import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quranlab_tajweedformer/quranlab_tajweedformer.dart';

import '../../data/quran/quran_providers.dart';
import 'ayah_finder.dart';
import 'take_lane.dart';

/// Scan, recitation (notes/scan-design.md, 6 Dec 2026): Quran Lab's
/// TajweedFormer SDK hears the recitation on the phone and reports the sounds
/// it heard; [AyahFinder] says which ayat they were. Nothing here judges the
/// recitation.

/// The app key, from the git-ignored `quranlab.json`
/// (`flutter run --dart-define-from-file=quranlab.json`). Empty without it.
const quranLabKey = String.fromEnvironment('QURANLAB_KEY');

/// Debug only: play the model's first sample clip instead of the microphone
/// and print what was heard and `client.diagnose()`.
const quranLabSample = bool.fromEnvironment('QURANLAB_SAMPLE');

/// Longest take, in seconds.
const scanMaxSeconds = 300;

/// The rate the recorder captures at and the session is fed at.
const scanSampleRate = 16000;

Future<TajweedClient>? _client;

/// The one client of this process.
Future<TajweedClient> tajweedClient() =>
    _client ??= TajweedClient.create(quranLabKey).catchError((Object e) {
      _client = null;
      throw e;
    });

/// Downloads the model ahead of the first recitation (about 56 MB, once).
/// Called at launch; a failure here is retried by the next [RecitationScan].
Future<void> prefetchRecitationModel() async {
  if (quranLabKey.isEmpty) return;
  try {
    await (await tajweedClient()).prefetch();
  } on Object catch (e) {
    debugPrint('Quran Lab prefetch: $e');
  }
}

/// The open take, whichever screen started it.
final _lane = TakeLane<TajweedSession>(close: (s) => s.cancel());

enum RecitationStage { preparing, listening, finding, done, failed }

@immutable
class RecitationState {
  const RecitationState({
    this.stage = RecitationStage.preparing,
    this.downloaded = 0,
    this.total = 0,
    this.heard = '',
    this.range,
    this.error,
  });

  final RecitationStage stage;

  /// Model download, in bytes (0 of 0 once it is on the phone).
  final int downloaded, total;

  /// What the model heard so far, as its unit names.
  final String heard;
  final AyahRange? range;

  /// A [TajweedErrorCode], or `not_set_up` when the app has no key.
  final String? error;

  RecitationState copyWith({
    RecitationStage? stage,
    int? downloaded,
    int? total,
    String? heard,
    AyahRange? Function()? range,
    String? Function()? error,
  }) => RecitationState(
    stage: stage ?? this.stage,
    downloaded: downloaded ?? this.downloaded,
    total: total ?? this.total,
    heard: heard ?? this.heard,
    range: range != null ? range() : this.range,
    error: error != null ? error() : this.error,
  );
}

/// One take: [start] opens the model and a session (audio pushed before
/// then is held), [push] feeds it, [finish] ends it and finds the ayat.
class RecitationScan extends Notifier<RecitationState> {
  TajweedModel? _model;
  TajweedSession? _session;
  StreamSubscription<TajweedChunk>? _chunks;
  final _held = <Int16List>[];
  Future<void>? _opening;

  /// Goes up with each take started or thrown away: work for an older one
  /// stops and leaves [state] alone.
  var _take = 0;

  bool _current(int take) => ref.mounted && take == _take;

  @override
  RecitationState build() {
    ref.onDispose(() {
      unawaited(_chunks?.cancel());
      final s = _session;
      if (s != null) unawaited(_lane.cancel(s));
    });
    return const RecitationState();
  }

  /// Opens the model (downloading it the first time) and a new take.
  Future<void> start() {
    state = const RecitationState();
    _held.clear();
    return _opening = _open(++_take);
  }

  Future<void> _open(int take) async {
    if (quranLabKey.isEmpty) {
      state = state.copyWith(
        stage: RecitationStage.failed,
        error: () => 'not_set_up',
      );
      return;
    }
    try {
      final client = await tajweedClient();
      final model = _model ??= await client.model(
        onProgress: (done, total) {
          if (_current(take)) {
            state = state.copyWith(downloaded: done, total: total);
          }
        },
      );
      final session = await _lane.open(
        () => model.session(
          options: const TajweedSessionOptions(sampleRate: scanSampleRate),
        ),
        wanted: () => _current(take),
      );
      if (session == null) return;
      if (!_current(take)) return await _lane.cancel(session);
      _session = session;
      _chunks = session.chunks.listen((c) {
        if (_current(take)) state = state.copyWith(heard: c.decoded.text);
      });
      for (final s in _held) {
        unawaited(session.pushInt16(s).catchError((_) {}));
      }
      _held.clear();
      state = state.copyWith(stage: RecitationStage.listening);
    } on TajweedError catch (e) {
      if (!_current(take)) return;
      state = state.copyWith(
        stage: RecitationStage.failed,
        error: () => e.code,
      );
    }
  }

  /// PCM16 mono at [scanSampleRate], as the recorder streams it.
  void push(Uint8List pcm) {
    if (pcm.lengthInBytes < 2) return;
    final copy = Uint8List.fromList(pcm);
    final samples = copy.buffer.asInt16List(0, copy.lengthInBytes ~/ 2);
    final s = _session;
    if (s == null) {
      _held.add(samples);
    } else {
      unawaited(s.pushInt16(samples).catchError((_) {}));
    }
  }

  /// Ends the take, finds the ayat it recited and reports them to Quran Lab
  /// (one ayah search per take).
  Future<void> finish() async {
    final take = _take;
    await _opening;
    if (!_current(take)) return;
    final session = _session;
    if (session == null || state.stage == RecitationStage.failed) return;
    state = state.copyWith(stage: RecitationStage.finding);
    try {
      final heads = await session.finish();
      _lane.ended(session);
      if (!_current(take)) return;
      await _chunks?.cancel();
      final decoded = heads.decoded();
      final tokens = _model!.tokens;
      final heard = [
        for (final t in decoded.tokens)
          if (t.id != tokens.blank && t.id != tokens.wordBar) t.id,
      ];
      if (!_current(take)) return;
      final finder = await ref.read(ayahFinderProvider.future);
      final range = finder.find(heard);
      if (range != null) {
        await session.reportRecited(
          surah: range.surah,
          ayahFrom: range.from,
          ayahTo: range.to,
        );
      }
      if (!_current(take)) return;
      state = state.copyWith(
        stage: RecitationStage.done,
        heard: decoded.text,
        range: () => range,
      );
    } on TajweedError catch (e) {
      await _lane.cancel(session);
      if (!_current(take)) return;
      state = state.copyWith(
        stage: RecitationStage.failed,
        error: () => e.code,
      );
    } finally {
      if (identical(_session, session)) _session = null;
    }
  }

  /// Throws the take away.
  Future<void> cancel() async {
    final take = ++_take;
    final s = _session;
    _session = null;
    _held.clear();
    await _chunks?.cancel();
    if (s != null) await _lane.cancel(s);
    if (_current(take)) state = const RecitationState();
  }

  /// Debug only: run the model's first sample clip and print what it heard.
  Future<void> playSample() async {
    final client = await tajweedClient();
    final model = _model ??= await client.model();
    final session = await model.listenFrom(model.sampleClips.first);
    await for (final c in session.chunks) {
      state = state.copyWith(
        stage: RecitationStage.listening,
        heard: c.decoded.text,
      );
      if (c.decoded.isFinal) {
        debugPrint('Quran Lab heard: ${c.decoded.text}');
        break;
      }
    }
    debugPrint('Quran Lab diagnose: ${await client.diagnose()}');
    state = state.copyWith(stage: RecitationStage.done);
  }
}

final recitationProvider =
    NotifierProvider.autoDispose<RecitationScan, RecitationState>(
      RecitationScan.new,
    );

/// Every ayah's expected units, read once from the model's reference data
/// and kept on the phone per model build.
final ayahFinderProvider = FutureProvider<AyahFinder>((ref) async {
  final client = await tajweedClient();
  final model = await client.model();
  final dir = await getApplicationSupportDirectory();
  final cache = File(
    '${dir.path}/quranlab-units-${model.version}-${model.build}.json',
  );
  final units = <(int, int), List<int>>{};
  if (cache.existsSync()) {
    try {
      for (final row in jsonDecode(await cache.readAsString()) as List) {
        final r = row as List;
        units[(r[0] as int, r[1] as int)] = (r[2] as List).cast<int>();
      }
      return AyahFinder(units);
    } on Object {
      units.clear();
    }
  }
  final reference = model.reference;
  if (reference == null) {
    throw const TajweedError(
      TajweedErrorCode.referenceMissing,
      'No reference data for this model.',
    );
  }
  await reference.fetch();
  final surahs = await ref.read(surahsProvider.future);
  final word = model.tokens.wordBar;
  for (final s in surahs) {
    for (var a = 1; a <= s.ayahCount; a++) {
      final u = await reference.units(s.surah, a);
      units[(s.surah, a)] = [
        for (final id in u.units)
          if (id != word) id,
      ];
    }
  }
  await cache.writeAsString(
    jsonEncode([
      for (final e in units.entries) [e.key.$1, e.key.$2, e.value],
    ]),
  );
  return AyahFinder(units);
});
