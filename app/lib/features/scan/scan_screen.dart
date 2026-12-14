import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quranlab_tajweedformer/quranlab_tajweedformer.dart'
    show TajweedErrorCode;
import 'package:record/record.dart';

import '../../components/screen_tint.dart';
import '../../data/quran/quran_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../quran/quran_text.dart';
import '../search/search_screen.dart' show searchHeroTag;
import 'recitation.dart';
import 'record_pill.dart';

/// Scan (recitation): opens from the mic on the search pill and starts
/// listening at once. The pill at the bottom works like a voice message: ✕
/// discards, the waveform follows the voice, ■ stops, ↑ sends. Quran Lab's
/// SDK hears the recitation on the phone; after send, the ayah it was shows.
class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back_rounded, color: c.ink),
          onPressed: () {
            unawaited(ref.read(recitationProvider.notifier).cancel());
            context.pop();
          },
        ),
        title: Text(l.scanTitle, style: t.text.displayM.copyWith(color: c.ink)),
      ),
      body: ScanView(onClose: () => context.pop()),
    );
  }
}

/// Recording a recitation and finding its ayah: the recording pill and what
/// is heard. On its own screen (the pill at the bottom), or under the search
/// bar (the pill under the time, ✕ going back to typing).
class ScanView extends ConsumerStatefulWidget {
  const ScanView({super.key, required this.onClose, this.inline = false});

  /// ✕ before sending: the take is thrown away and this is closed.
  final VoidCallback onClose;

  /// Under the search bar: the pill sits in the page, under the time.
  final bool inline;

  @override
  ConsumerState<ScanView> createState() => _ScanScreenState();
}

enum _Phase { ready, recording, stopped, working }

class _ScanScreenState extends ConsumerState<ScanView> {
  final _recorder = AudioRecorder();
  var _phase = _Phase.ready;

  /// From the tap until the microphone runs (a few seconds the first time):
  /// another tap must not open a second take over this one.
  var _starting = false;
  var _seconds = 0;
  var _micOff = false;
  var _levels = const <double>[];
  Timer? _tick;
  StreamSubscription<Amplitude>? _amp;
  StreamSubscription<Uint8List>? _audio;

  /// Samples kept for the waveform (more than the pill can show).
  static const _keep = 160;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (kDebugMode && quranLabSample) {
        setState(() => _phase = _Phase.working);
        unawaited(ref.read(recitationProvider.notifier).playSample());
      } else {
        // Opened from the mic: start listening straight away.
        _record();
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_amp?.cancel());
    unawaited(_audio?.cancel());
    unawaited(_recorder.dispose());
    super.dispose();
  }

  Future<void> _record() async {
    if (_starting || _phase != _Phase.ready) return;
    _starting = true;
    try {
      await _startRecording();
    } finally {
      _starting = false;
    }
  }

  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) {
      if (mounted) setState(() => _micOff = true);
      return;
    }
    if (!mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    final scan = ref.read(recitationProvider.notifier);
    unawaited(scan.start());
    final audio = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: scanSampleRate,
        numChannels: 1,
      ),
    );
    // Left while the microphone was starting.
    if (!mounted) return;
    _audio = audio.listen(scan.push);
    setState(() {
      _phase = _Phase.recording;
      _seconds = 0;
      _micOff = false;
      _levels = const [];
    });
    _amp = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 70))
        .listen((a) {
          // dBFS: about -50 is a quiet room, 0 the loudest.
          final v = ((a.current + 50) / 50).clamp(0.0, 1.0);
          final next = [..._levels, v];
          setState(
            () => _levels = next.length > _keep
                ? next.sublist(next.length - _keep)
                : next,
          );
        });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
      if (_seconds >= scanMaxSeconds) _send();
    });
    if (ref.read(recitationProvider).stage == RecitationStage.failed) {
      await _failed();
    }
  }

  /// The take could not open: stop the microphone, ready to try again.
  Future<void> _failed() async {
    if (_phase != _Phase.recording && _phase != _Phase.stopped) return;
    await _end();
    if (mounted) setState(() => _phase = _Phase.ready);
  }

  /// Ends the capture; the take stays open until it is sent or discarded.
  Future<void> _end() async {
    if (_phase != _Phase.recording) return;
    _tick?.cancel();
    await _amp?.cancel();
    _amp = null;
    await _recorder.stop();
    await _audio?.cancel();
    _audio = null;
  }

  Future<void> _stop() async {
    unawaited(HapticFeedback.selectionClick());
    await _end();
    if (mounted) setState(() => _phase = _Phase.stopped);
  }

  Future<void> _send() async {
    unawaited(HapticFeedback.mediumImpact());
    await _end();
    if (!mounted) return;
    setState(() => _phase = _Phase.working);
    await ref.read(recitationProvider.notifier).finish();
    if (mounted) setState(() => _phase = _Phase.ready);
  }

  /// ✕: while finding, stop; otherwise throw the take away and leave.
  Future<void> _discard() async {
    final scan = ref.read(recitationProvider.notifier);
    if (_phase == _Phase.working) {
      await scan.cancel();
      if (mounted) setState(() => _phase = _Phase.ready);
      return;
    }
    await _end();
    await scan.cancel();
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(recitationProvider);
    ref.listen(recitationProvider.select((s) => s.stage), (_, stage) {
      if (stage == RecitationStage.failed) unawaited(_failed());
    });
    final pill = RecordPill(
      mode: switch (_phase) {
        _Phase.ready => RecordPillMode.ready,
        _Phase.recording => RecordPillMode.recording,
        _Phase.stopped => RecordPillMode.stopped,
        _Phase.working => RecordPillMode.working,
      },
      levels: _levels,
      onRecord: _record,
      onDiscard: _discard,
      onStop: _stop,
      onSend: _send,
    );
    final body = Expanded(
      child: _Body(
        state: s,
        micOff: _micOff,
        seconds: _seconds,
        taking: _phase != _Phase.ready,
        pill: widget.inline ? pill : null,
      ),
    );
    if (widget.inline) return Column(children: [body]);
    return Column(
      children: [
        body,
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            MediaQuery.viewPaddingOf(context).bottom + 12,
          ),
          child: Hero(tag: searchHeroTag, child: pill),
        ),
      ],
    );
  }
}

/// Above the pill (or around it, under the search bar): the model download,
/// the time, then the ayah found.
class _Body extends ConsumerWidget {
  const _Body({
    required this.state,
    required this.micOff,
    required this.seconds,
    required this.taking,
    this.pill,
  });
  final RecitationState state;
  final bool micOff, taking;
  final int seconds;

  /// Under the search bar: the record pill, shown in the page.
  final Widget? pill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final s = state;
    const red = Color(0xFFD64545);
    String mmss(int v) => '${v ~/ 60}:${(v % 60).toString().padLeft(2, '0')}';

    final pill = this.pill == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: this.pill,
          );
    Widget centre(String text, {Color? color}) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: t.text.labelL.copyWith(
                color: color ?? c.muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          ?pill,
        ],
      ),
    );

    if (micOff) return centre(l.scanMicOff, color: red);
    if (s.stage == RecitationStage.failed) {
      return centre(switch (s.error) {
        'not_set_up' => l.scanNotSetUp,
        TajweedErrorCode.needsConnection => l.scanOffline,
        TajweedErrorCode.downloadFailed => l.scanTryLater,
        final e => l.scanFailed(e ?? ''),
      }, color: red);
    }
    if (s.stage == RecitationStage.done && !taking) {
      final r = s.range;
      if (r == null) return centre(l.scanNoneFound);
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          if (pill != null)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: pill),
          for (var a = r.from; a <= r.to; a++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AyahCard(surah: r.surah, ayah: a),
            ),
        ],
      );
    }
    final downloading = s.stage == RecitationStage.preparing && s.total > 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          downloading
              ? l.scanDownloading(
                  (s.downloaded / 1e6).round(),
                  (s.total / 1e6).round(),
                )
              : s.stage == RecitationStage.finding
              ? l.scanFinding
              : taking
              ? '${mmss(seconds)} / ${mmss(scanMaxSeconds)}'
              : l.scanRecite,
          style: t.text.labelL.copyWith(
            color: c.muted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        // Under the search bar: record, stop and send right here.
        ?pill,
      ],
    );
  }
}

class _AyahCard extends ConsumerWidget {
  const _AyahCard({required this.surah, required this.ayah});
  final int surah, ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final a = ref.watch(ayahAtProvider((surah, ayah))).value;
    final surahs = ref.watch(surahsProvider).value ?? const <SurahData>[];
    final name = surahs.length >= surah ? surahs[surah - 1].nameTranslit : '';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () => context.push('/quran/$surah/$ayah'),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: ScreenTint.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                '$name $surah:$ayah',
                style: t.text.labelL.copyWith(color: c.ink),
              ),
              if (a != null)
                Text(
                  quranForDisplay(a.textUthmani),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: t.text.arabicM.copyWith(color: c.ink),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
