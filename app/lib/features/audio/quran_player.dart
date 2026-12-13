import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../data/choices/choices.dart';
import '../../data/choices/extra_pack_db.dart' show ExtraPackDb, wordTimings;
import '../../data/quran/quran_pack_db.dart' show RecitationsOfSurahResult;
import '../../data/quran/quran_providers.dart';
import '../quran/reading_settings.dart' show readingSettingsProvider;
import 'waqf.dart';

/// The only reciter in the pack for now (Quran Foundation recitation 6).
/// The built-in reciter (the tajweed examples are his).
const reciterName = 'Mahmoud Khalil Al-Husary';

/// The reciter chosen in the settings.
final reciterNameProvider = Provider<String>(
  (ref) =>
      choiceOf(reciterChoices, ref.watch(readingSettingsProvider).reciter).name,
);

/// One item of the playlist: an ayah's file, or a piece of it between waqf
/// signs ([piece] of [pieces]).
class AyahClip {
  const AyahClip({
    required this.ayah,
    required this.url,
    this.piece = 0,
    this.pieces = 1,
    this.start,
    this.end,
  });
  final int ayah, piece, pieces;
  final String url;

  /// Where the piece starts and ends in the file (null: its start / end).
  final Duration? start, end;

  bool get lastPiece => piece == pieces - 1;
}

/// The audio engine behind [QuranPlayer]: a playlist of ayah clips. A thin
/// seam so tests can use a fake instead of a real player.
abstract class AyahAudio {
  Stream<int?> get indexStream;
  Stream<bool> get playingStream;
  Stream<Duration> get positionStream;

  /// Length of the current clip, once known.
  Stream<Duration?> get durationStream;

  /// Fires when the last clip in the playlist has finished.
  Stream<void> get completedStream;
  Duration? get duration;
  Future<void> load(List<AyahClip> clips, {required int index});
  Future<void> play();
  Future<void> pause();
  Future<void> seekToIndex(int index);
  Future<void> setSpeed(double speed);
  Future<void> stop();
  Future<void> dispose();
}

/// [AyahAudio] on just_audio: streams each clip and moves on to the next
/// without a gap.
class JustAudioAyahAudio implements AyahAudio {
  final _p = ja.AudioPlayer();

  @override
  Stream<int?> get indexStream => _p.currentIndexStream;
  @override
  Stream<bool> get playingStream => _p.playingStream;
  @override
  Stream<Duration> get positionStream => _p.positionStream;
  @override
  Stream<Duration?> get durationStream => _p.durationStream;
  @override
  Stream<void> get completedStream =>
      _p.processingStateStream.where((s) => s == ja.ProcessingState.completed);
  @override
  Duration? get duration => _p.duration;

  @override
  Future<void> load(List<AyahClip> clips, {required int index}) =>
      _p.setAudioSources([
        for (final c in clips)
          if (c.start == null && c.end == null)
            ja.AudioSource.uri(Uri.parse(c.url))
          else
            ja.ClippingAudioSource(
              child: ja.ProgressiveAudioSource(Uri.parse(c.url)),
              start: c.start,
              end: c.end,
            ),
      ], initialIndex: index);

  @override
  Future<void> play() async => _p.play();
  @override
  Future<void> pause() => _p.pause();
  @override
  Future<void> seekToIndex(int index) => _p.seek(Duration.zero, index: index);
  @override
  Future<void> setSpeed(double speed) => _p.setSpeed(speed);
  @override
  Future<void> stop() => _p.stop();
  @override
  Future<void> dispose() => _p.dispose();
}

final ayahAudioProvider = Provider<AyahAudio>((ref) {
  final a = JustAudioAyahAudio();
  ref.onDispose(a.dispose);
  return a;
});

/// Waqf pieces of ayat [from]..[to] (ayah ids) for a reciter, from the word
/// timings of [ownPack] (the reciter's own pack) or the Quran pack. Ayat
/// without timings get none (they play whole).
typedef WaqfPiecesOf = Future<Map<int, List<AyahPiece>>> Function(
  String reciter,
  ExtraPackDb? ownPack,
  int from,
  int to,
);

final waqfPiecesProvider = Provider<WaqfPiecesOf>(
  (ref) => (reciter, ownPack, from, to) async {
    final db = ref.read(quranDbProvider);
    if (db == null) return const {};
    final words = await db.wordsByAyah(from, to);
    final timings = ownPack != null
        ? await ownPack.timings(reciter, from, to)
        : await wordTimings(db, reciter, from, to);
    return {
      for (final e in words.entries)
        e.key: waqfPieces(e.value, timings[e.key] ?? const {}),
    };
  },
);

/// How a range is played: its ayat, and how many times each waqf piece,
/// each ayah and the whole range play (0 = without end).
class RepeatPlan {
  const RepeatPlan({
    required this.from,
    required this.to,
    this.ayahTimes = 1,
    this.rangeTimes = 1,
    this.waqf = false,
    this.waqfTimes = 1,
  });
  final int from, to, ayahTimes, rangeTimes, waqfTimes;
  final bool waqf;
}

/// Repeat counts offered: once, twice, three times, without end.
const repeatTimes = [1, 2, 3, 0];

/// What is playing: ayat [from]..[to] of a surah, each waqf piece, each ayah
/// and the whole range repeated as chosen.
class PlaybackState {
  const PlaybackState({
    required this.surah,
    required this.ayahCount,
    required this.ayah,
    required this.from,
    required this.to,
    this.piece = 0,
    this.pieces = 1,
    this.playing = false,
    this.speed = 1.0,
    this.follow = true,
    this.ayahTimes = 1,
    this.rangeTimes = 1,
    this.waqf = false,
    this.waqfTimes = 1,
    this.waqfAllowed = false,
    this.pieceRound = 1,
    this.ayahRound = 1,
    this.rangeRound = 1,
  });

  final int surah, ayahCount;

  /// The range played (1-based ayat of the surah, inclusive).
  final int from, to;

  /// Whether reading screens follow along (turn pages, scroll). False for
  /// playback that isn't reading, like a tajweed example.
  final bool follow;

  /// The ayah now playing, and which of its waqf pieces.
  final int ayah, piece, pieces;
  final bool playing;
  final double speed;

  /// Times each waqf piece, each ayah and the range play (0 = without end).
  final int ayahTimes, rangeTimes, waqfTimes;

  /// Break ayat at waqf signs. Only playback started from the ayah-by-ayah
  /// screen can ([waqfAllowed]).
  final bool waqf, waqfAllowed;

  /// Which time this is of the piece, the ayah and the range.
  final int pieceRound, ayahRound, rangeRound;

  bool get wholeSurah => from == 1 && to == ayahCount;

  /// Anything repeats.
  bool get repeats =>
      ayahTimes != 1 || rangeTimes != 1 || (waqf && waqfTimes != 1);

  RepeatPlan get plan => RepeatPlan(
    from: from,
    to: to,
    ayahTimes: ayahTimes,
    rangeTimes: rangeTimes,
    waqf: waqf,
    waqfTimes: waqfTimes,
  );

  PlaybackState copyWith({
    int? ayah,
    int? piece,
    int? pieces,
    bool? playing,
    double? speed,
    int? pieceRound,
    int? ayahRound,
    int? rangeRound,
  }) => PlaybackState(
    surah: surah,
    ayahCount: ayahCount,
    ayah: ayah ?? this.ayah,
    from: from,
    to: to,
    piece: piece ?? this.piece,
    pieces: pieces ?? this.pieces,
    playing: playing ?? this.playing,
    speed: speed ?? this.speed,
    follow: follow,
    ayahTimes: ayahTimes,
    rangeTimes: rangeTimes,
    waqf: waqf,
    waqfTimes: waqfTimes,
    waqfAllowed: waqfAllowed,
    pieceRound: pieceRound ?? this.pieceRound,
    ayahRound: ayahRound ?? this.ayahRound,
    rangeRound: rangeRound ?? this.rangeRound,
  );
}

/// Plays recitation ayah by ayah (or waqf piece by piece). Null state means
/// nothing is loaded.
class QuranPlayer extends Notifier<PlaybackState?> {
  final _subs = <StreamSubscription<Object?>>[];

  static const speedSteps = [1.0, 1.25, 1.5, 0.75];

  /// The playlist, and the index of the clip now playing.
  var _clips = const <AyahClip>[];
  var _at = 0;

  /// Speed and repeat counts outlive a closed player.
  var _kept = const RepeatPlan(from: 1, to: 1);
  var _keptSpeed = 1.0;

  AyahAudio get _audio => ref.read(ayahAudioProvider);

  @override
  PlaybackState? build() {
    final audio = ref.watch(ayahAudioProvider);
    _subs
      ..add(audio.indexStream.listen(_onIndex))
      ..add(
        audio.playingStream.listen((p) {
          final s = state;
          if (s != null && s.playing != p) state = s.copyWith(playing: p);
        }),
      )
      ..add(audio.completedStream.listen((_) => _finished(_at, ended: true)));
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _subs.clear();
    });
    return null;
  }

  /// Plays [surah] from [ayah] on, keeping the speed and repeat counts.
  /// Only ayat [from]..[to] are loaded (default: [ayah]..[to] when [to] is
  /// given, else the whole surah). [waqfAllowed]: started from the
  /// ayah-by-ayah screen, where ayat may break at waqf signs.
  Future<void> playFrom(
    int surah,
    int ayah, {
    int? from,
    int? to,
    bool follow = true,
    bool autoplay = true,
    bool waqfAllowed = false,
    RepeatPlan? plan,
  }) async {
    final db = ref.read(quranDbProvider);
    if (db == null) return;
    // The chosen reciter: built in, or from their own pack (downloaded the
    // first time; al-Husary plays until it is in).
    final reciter = ref.read(readingSettingsProvider).reciter;
    final pack = reciterPack(reciter);
    var rows = await db.recitationsOfSurah(defaultReciter, surah).get();
    ExtraPackDb? ownPack;
    if (pack != null) {
      final extra = ref.read(extraPackProvider(pack));
      if (extra != null && rows.isNotEmpty) {
        final own = await extra.recitation(
          reciter,
          rows.first.ayahId,
          rows.last.ayahId,
        );
        if (own.length == rows.length) {
          ownPack = extra;
          rows = [
            for (final r in own)
              RecitationsOfSurahResult(
                ayahId: r.ayahId,
                url: r.url,
                durationMs: r.durationMs,
              ),
          ];
        }
      }
    }
    if (rows.isEmpty) return;
    final previous = state;
    if (previous != null) {
      _kept = previous.plan;
      _keptSpeed = previous.speed;
    }
    if (plan != null) _kept = plan;
    final k = _kept;
    final count = rows.length;
    final start = ayah.clamp(1, count);
    final first = (from ?? (to == null ? 1 : start)).clamp(1, start);
    final last = (to ?? count).clamp(start, count);
    final waqf = waqfAllowed && k.waqf;
    final pieces = waqf
        ? await ref.read(waqfPiecesProvider)(
            ownPack == null ? defaultReciter : reciter,
            ownPack,
            rows[first - 1].ayahId,
            rows[last - 1].ayahId,
          )
        : const <int, List<AyahPiece>>{};
    _clips = [
      for (var n = first; n <= last; n++)
        ...switch (pieces[rows[n - 1].ayahId]) {
          final ps? when ps.length > 1 => [
            for (var i = 0; i < ps.length; i++)
              AyahClip(
                ayah: n,
                url: rows[n - 1].url,
                piece: i,
                pieces: ps.length,
                start: Duration(milliseconds: ps[i].start),
                end: ps[i].end == null
                    ? null
                    : Duration(milliseconds: ps[i].end!),
              ),
          ],
          _ => [AyahClip(ayah: n, url: rows[n - 1].url)],
        },
    ];
    _at = _firstOf(start);
    state = _shown(
      _at,
      PlaybackState(
        surah: surah,
        ayahCount: count,
        ayah: start,
        from: first,
        to: last,
        playing: autoplay,
        speed: _keptSpeed,
        follow: follow,
        ayahTimes: k.ayahTimes,
        rangeTimes: k.rangeTimes,
        waqf: k.waqf,
        waqfTimes: k.waqfTimes,
        waqfAllowed: waqfAllowed,
      ),
    );
    await _audio.load(_clips, index: _at);
    await _audio.setSpeed(_keptSpeed);
    if (autoplay) unawaited(_audio.play());
  }

  /// Plays [plan] (a range of [surah] and its repeat counts) from its start.
  Future<void> playRange(
    int surah,
    RepeatPlan plan, {
    bool waqfAllowed = false,
    bool autoplay = true,
  }) async {
    await _audio.pause();
    await playFrom(
      surah,
      plan.from,
      from: plan.from,
      to: plan.to,
      autoplay: autoplay,
      waqfAllowed: waqfAllowed,
      plan: plan,
    );
  }

  /// Moves to [ayah] of the surah now loaded, paused, ready for Play
  /// (e.g. after scrolling the player to an ayah). Keeps the range if
  /// [ayah] is inside it; one repeating ayah moves to [ayah].
  Future<void> cue(int ayah) async {
    final s = state;
    if (s == null) return;
    await _audio.pause();
    if (s.from == s.to || ayah < s.from || ayah > s.to) {
      final one = s.from == s.to;
      await playFrom(
        s.surah,
        ayah,
        from: one ? ayah : null,
        to: one ? ayah : null,
        follow: s.follow,
        autoplay: false,
        waqfAllowed: s.waqfAllowed,
      );
      return;
    }
    await _seekTo(_firstOf(ayah));
    state = state?.copyWith(playing: false);
  }

  /// Reloads what is playing (e.g. another reciter), from the current ayah.
  Future<void> reload() async {
    final s = state;
    if (s == null) return;
    await _audio.pause();
    await playFrom(
      s.surah,
      s.ayah,
      from: s.from,
      to: s.to,
      follow: s.follow,
      autoplay: false,
      waqfAllowed: s.waqfAllowed,
    );
  }

  /// Pauses if playing (no-op otherwise).
  Future<void> pause() async {
    if (state?.playing ?? false) await _audio.pause();
  }

  /// Plays one ayah only. [follow] false keeps reading screens where they
  /// are (e.g. a tajweed example).
  Future<void> playAyah(int surah, int ayah, {bool follow = true}) =>
      playFrom(surah, ayah, to: ayah, follow: follow);

  int _firstOf(int ayah) {
    final i = _clips.indexWhere((c) => c.ayah == ayah);
    return i < 0 ? 0 : i;
  }

  /// [s] showing clip [i].
  PlaybackState _shown(int i, PlaybackState s) {
    if (_clips.isEmpty) return s;
    final c = _clips[i];
    return s.copyWith(ayah: c.ayah, piece: c.piece, pieces: c.pieces);
  }

  void _onIndex(int? index) {
    if (state == null || index == null || index >= _clips.length) return;
    if (index == _at) return;
    if (index == _at + 1) {
      _finished(_at);
      return;
    }
    _at = index;
    state = _shown(index, state!);
  }

  /// Clip [i] has finished ([ended]: it was the last one, and playback
  /// stopped). Plays it, its ayah or the range again while rounds are left;
  /// otherwise moves on, or stops, ready to play the range again.
  void _finished(int i, {bool ended = false}) {
    final s = state;
    if (s == null || _clips.isEmpty) return;
    final c = _clips[i];
    bool more(int round, int times) => times == 0 || round < times;
    // Waqf pieces repeat on the ayah's first time; after that it plays
    // straight through.
    if (c.pieces > 1 && s.ayahRound == 1 && more(s.pieceRound, s.waqfTimes)) {
      _again(i, s.copyWith(pieceRound: s.pieceRound + 1), ended);
      return;
    }
    if (c.lastPiece && more(s.ayahRound, s.ayahTimes)) {
      _again(
        _firstOf(c.ayah),
        s.copyWith(ayahRound: s.ayahRound + 1, pieceRound: 1),
        ended,
      );
      return;
    }
    if (i == _clips.length - 1) {
      if (more(s.rangeRound, s.rangeTimes)) {
        _again(
          0,
          s.copyWith(rangeRound: s.rangeRound + 1, ayahRound: 1, pieceRound: 1),
          ended,
        );
        return;
      }
      _at = 0;
      unawaited(_audio.pause().then((_) => _audio.seekToIndex(0)));
      state = _shown(
        0,
        s.copyWith(pieceRound: 1, ayahRound: 1, rangeRound: 1, playing: false),
      );
      return;
    }
    _at = i + 1;
    state = _shown(
      i + 1,
      s.copyWith(pieceRound: 1, ayahRound: c.lastPiece ? 1 : s.ayahRound),
    );
  }

  /// Plays clip [i] again with [s]'s rounds.
  void _again(int i, PlaybackState s, bool ended) {
    _at = i;
    state = _shown(i, s.copyWith(playing: true));
    final seek = _audio.seekToIndex(i);
    if (ended) unawaited(seek.then((_) => _audio.play()));
  }

  Future<void> _seekTo(int i) async {
    final s = state;
    if (s == null) return;
    _at = i;
    state = _shown(i, s.copyWith(pieceRound: 1, ayahRound: 1));
    await _audio.seekToIndex(i);
  }

  Future<void> toggle() async {
    final s = state;
    if (s == null) return;
    s.playing ? await _audio.pause() : unawaited(_audio.play());
  }

  Future<void> next() => _jump(1);
  Future<void> previous() => _jump(-1);

  /// The next or previous ayah in the range; one repeating ayah moves on.
  Future<void> _jump(int by) async {
    final s = state;
    if (s == null) return;
    final to = s.ayah + by;
    if (s.from == s.to) {
      if (to < 1 || to > s.ayahCount) return;
      await playFrom(
        s.surah,
        to,
        to: to,
        follow: s.follow,
        autoplay: s.playing,
        waqfAllowed: s.waqfAllowed,
      );
      return;
    }
    await _seekTo(_firstOf(to.clamp(s.from, s.to)));
  }

  Future<void> cycleSpeed() async {
    final s = state;
    if (s == null) return;
    final i = speedSteps.indexOf(s.speed);
    final speed = speedSteps[(i + 1) % speedSteps.length];
    state = s.copyWith(speed: speed);
    await _audio.setSpeed(speed);
  }

  Future<void> close() async {
    final s = state;
    if (s != null) {
      _kept = s.plan;
      _keptSpeed = s.speed;
    }
    await _audio.stop();
    _clips = const [];
    state = null;
  }
}

final quranPlayerProvider = NotifierProvider<QuranPlayer, PlaybackState?>(
  QuranPlayer.new,
);

/// Position in the current ayah, and its length (for the full player).
final audioPositionProvider = StreamProvider<Duration>(
  (ref) => ref.watch(ayahAudioProvider).positionStream,
);
final audioDurationProvider = StreamProvider<Duration?>(
  (ref) => ref.watch(ayahAudioProvider).durationStream,
);
