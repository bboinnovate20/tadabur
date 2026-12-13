import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_whisper_ggml/flutter_whisper.dart';

import '../search/quran_search.dart';
import 'scan_pipeline.dart';

/// Scan, audio, on the phone (notes/scan-design.md): a recorded clip (up to
/// 5 min) is transcribed in English, the Arabic quotes are re-read with Arabic
/// forced, and the ayat they quote are found. Every step reports as it goes,
/// so the screen can show what is happening.

/// Longest clip, in seconds.
const scanMaxSeconds = 300;

/// The speech model: whisper.cpp "small", 5-bit (181 MB), downloaded once on
/// first use. "base" (57 MB) is faster but weaker on Arabic.
const scanModel = WhisperModels.smallQ5_1;

enum ScanStep { model, transcribe, arabic, search }

enum StepStatus { waiting, running, done, skipped }

class ScanState {
  const ScanState({
    this.steps = const {},
    this.detail = '',
    this.english = const [],
    this.arabic = const [],
    this.matches = const [],
    this.refs = const [],
    this.error,
    this.finished = false,
    this.seconds = const {},
  });

  final Map<ScanStep, StepStatus> steps;

  /// One line on the running step: "Downloading 41 of 181 MB", "0:40 of 3:12".
  final String detail;
  final List<Segment> english, arabic;
  final List<QuranMatch> matches;
  final List<SpokenRef> refs;
  final String? error;
  final bool finished;

  /// How long each step took (for measuring on devices).
  final Map<ScanStep, int> seconds;

  StepStatus status(ScanStep s) => steps[s] ?? StepStatus.waiting;

  ScanState copyWith({
    Map<ScanStep, StepStatus>? steps,
    String? detail,
    List<Segment>? english,
    List<Segment>? arabic,
    List<QuranMatch>? matches,
    List<SpokenRef>? refs,
    String? error,
    bool? finished,
    Map<ScanStep, int>? seconds,
  }) => ScanState(
    steps: steps ?? this.steps,
    detail: detail ?? this.detail,
    english: english ?? this.english,
    arabic: arabic ?? this.arabic,
    matches: matches ?? this.matches,
    refs: refs ?? this.refs,
    error: error ?? this.error,
    finished: finished ?? this.finished,
    seconds: seconds ?? this.seconds,
  );
}

/// Reads a 16 kHz mono PCM16 WAV (as the recorder writes it) into samples.
Float32List readWav16k(Uint8List bytes) {
  final b = ByteData.sublistView(bytes);
  var at = 12; // after "RIFF" size "WAVE"
  while (at + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(at, at + 4));
    final size = b.getUint32(at + 4, Endian.little);
    if (id == 'data') {
      final n = (size.clamp(0, bytes.length - at - 8)) ~/ 2;
      final out = Float32List(n);
      for (var i = 0; i < n; i++) {
        out[i] = b.getInt16(at + 8 + i * 2, Endian.little) / 32768.0;
      }
      return out;
    }
    at += 8 + size + (size.isOdd ? 1 : 0);
  }
  throw const FormatException('No audio data in the recording');
}

/// One attempt per window, no temperature fallback, and capped tokens: a weak
/// window can't loop (the first laptop test without these took 8.6 h on a
/// 3-min clip).
WhisperTranscribeConfig _config(String language) => WhisperTranscribeConfig(
  language: language,
  threads: Platform.numberOfProcessors.clamp(2, 6),
  noContext: true,
  temperature: 0,
  temperatureIncrement: 0,
  maxTokensPerSegment: 96,
);

class ScanController extends Notifier<ScanState> {
  FlutterWhisper? _whisper;
  var _cancelled = false;

  @override
  ScanState build() {
    ref.onDispose(() => _whisper?.dispose());
    return const ScanState();
  }

  void _set(ScanStep s, StepStatus v, {String detail = ''}) =>
      state = state.copyWith(steps: {...state.steps, s: v}, detail: detail);

  void _took(ScanStep s, Stopwatch w) => state = state.copyWith(
    seconds: {...state.seconds, s: w.elapsed.inSeconds},
  );

  void reset() {
    _cancelled = false;
    state = const ScanState();
  }

  void cancel() {
    _cancelled = true;
    _whisper?.cancel();
  }

  /// Runs every step on the WAV at [path].
  Future<void> run(String path) async {
    reset();
    try {
      final samples = readWav16k(await File(path).readAsBytes());
      final total = samples.length / 16000;

      // 1. The speech model, downloaded on first use.
      var w = Stopwatch()..start();
      _set(ScanStep.model, StepStatus.running);
      _whisper ??= await FlutterWhisper.loadModel(
        model: scanModel,
        config: const WhisperModelConfig(useGpu: false, flashAttention: false),
        onDownloadProgress: (p) => _set(
          ScanStep.model,
          StepStatus.running,
          detail: '${p.receivedBytes >> 20} / ${p.totalBytes >> 20} MB',
        ),
      );
      _took(ScanStep.model, w);
      _set(ScanStep.model, StepStatus.done);
      if (_cancelled) return;

      // 2. Transcribe in English; lines appear as they are written.
      w = Stopwatch()..start();
      _set(
        ScanStep.transcribe,
        StepStatus.running,
        detail: '0:00 / ${_mmss(total)}',
      );
      final english = <Segment>[];
      await _whisper!.transcribe(
        samples,
        config: _config('en'),
        onSegment: (s) {
          english.add(_seg(s, 0));
          state = state.copyWith(
            english: List.of(english),
            detail: '${_mmss(s.end.inMilliseconds / 1000)} / ${_mmss(total)}',
          );
        },
      );
      _took(ScanStep.transcribe, w);
      _set(ScanStep.transcribe, StepStatus.done);
      if (_cancelled) return;

      // 3. Re-read the Arabic quotes in Arabic.
      w = Stopwatch()..start();
      final ranges = arabicRanges(english);
      final arabic = <Segment>[];
      if (ranges.isEmpty) {
        _set(ScanStep.arabic, StepStatus.skipped);
      } else {
        for (final (i, r) in ranges.indexed) {
          _set(
            ScanStep.arabic,
            StepStatus.running,
            detail: '${i + 1} / ${ranges.length}',
          );
          final from = (r.start * 16000).floor();
          final to = (r.end * 16000).ceil().clamp(from, samples.length);
          await _whisper!.transcribe(
            Float32List.sublistView(samples, from, to),
            config: _config('ar'),
            onSegment: (s) {
              arabic.add(_seg(s, r.start));
              state = state.copyWith(arabic: List.of(arabic));
            },
          );
          if (_cancelled) return;
        }
        _set(ScanStep.arabic, StepStatus.done);
      }
      _took(ScanStep.arabic, w);

      // 4. Find the ayat quoted, and the references said aloud.
      w = Stopwatch()..start();
      _set(ScanStep.search, StepStatus.running);
      final index = await ref.read(quranSearchIndexProvider.future);
      final finder = QuranQuoteFinder(index.ayat);
      state = state.copyWith(
        matches: finder.find(arabic),
        refs: spokenReferences(english),
      );
      _took(ScanStep.search, w);
      _set(ScanStep.search, StepStatus.done);
      state = state.copyWith(finished: true);
    } on Object catch (e) {
      if (_cancelled) return;
      state = state.copyWith(error: '$e', finished: true);
    }
  }

  static Segment _seg(WhisperSegment s, double offset) => (
    start: offset + s.start.inMilliseconds / 1000,
    end: offset + s.end.inMilliseconds / 1000,
    text: s.text.trim(),
  );
}

String _mmss(double seconds) {
  final s = seconds.round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

final scanProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);
