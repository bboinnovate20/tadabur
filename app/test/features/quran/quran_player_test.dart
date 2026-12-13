import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/features/audio/quran_player.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart'
    show sharedPreferencesProvider;

/// Records what the player asks for and lets tests move the playlist on.
class FakeAyahAudio implements AyahAudio {
  final index = StreamController<int?>.broadcast(sync: true);
  final playing = StreamController<bool>.broadcast(sync: true);
  final completed = StreamController<void>.broadcast(sync: true);
  final calls = <String>[];
  List<AyahClip> clips = [];
  List<String> get urls => [for (final c in clips) c.url];

  @override
  Stream<int?> get indexStream => index.stream;
  @override
  Stream<bool> get playingStream => playing.stream;
  @override
  Stream<Duration> get positionStream => const Stream.empty();
  @override
  Stream<void> get completedStream => completed.stream;
  @override
  Stream<Duration?> get durationStream => const Stream.empty();
  @override
  Duration? get duration => null;
  @override
  Future<void> load(List<AyahClip> clips, {required int index}) async {
    this.clips = clips;
    calls.add('load ${clips.length} @$index');
  }

  @override
  Future<void> play() async => calls.add('play');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> seekToIndex(int i) async => calls.add('seek $i');
  @override
  Future<void> setSpeed(double s) async => calls.add('speed $s');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> dispose() async {}
}

void main() {
  late ProviderContainer c;
  late FakeAyahAudio audio;
  late QuranPackDb db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    audio = FakeAyahAudio();
    db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    c = ProviderContainer(
      overrides: [
        quranDbProvider.overrideWithValue(db),
        ayahAudioProvider.overrideWithValue(audio),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    c.read(quranPlayerProvider); // start listening
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  QuranPlayer player() => c.read(quranPlayerProvider.notifier);

  test('plays a surah from an ayah, using the pack\'s audio files', () async {
    await player().playFrom(18, 10);
    expect(audio.calls, ['load 20 @9', 'speed 1.0', 'play']);
    expect(audio.urls.every((u) => u.startsWith('https://')), isTrue);
    expect(c.read(quranPlayerProvider)!.ayah, 10);
    audio.index.add(10);
    expect(c.read(quranPlayerProvider)!.ayah, 11);
  });

  Future<void> plan(
    int surah,
    int from,
    int to, {
    int ayah = 1,
    int range = 1,
    bool waqf = false,
    int waqfTimes = 1,
    bool allowed = false,
  }) async {
    await player().playRange(
      surah,
      RepeatPlan(
        from: from,
        to: to,
        ayahTimes: ayah,
        rangeTimes: range,
        waqf: waqf,
        waqfTimes: waqfTimes,
      ),
      waqfAllowed: allowed,
    );
    audio.calls.clear();
  }

  PlaybackState now() => c.read(quranPlayerProvider)!;

  test('repeats each ayah the chosen number of times', () async {
    await plan(1, 1, 7, ayah: 3);
    await player().next(); // 1:2, at index 1
    audio.calls.clear();
    audio.index.add(2); // finished 1:2 once
    expect(audio.calls, ['seek 1']);
    expect(now().ayahRound, 2);
    audio.index.add(1);
    audio.index.add(2); // second time
    audio.index.add(1);
    audio.index.add(2); // third time: move on
    expect((now().ayah, now().ayahRound), (3, 1));
  });

  test('a range loads only its own ayat and ends on the first one', () async {
    await player().playFrom(1, 2, to: 3);
    expect(audio.calls, ['load 2 @0', 'speed 1.0', 'play']);
    audio.index.add(1); // second file = 1:3
    expect(now().ayah, 3);
    audio.calls.clear();
    audio.completed.add(null); // 1:3 finished: nothing after it is played
    await _settle();
    expect(audio.calls, ['pause', 'seek 0']);
    expect((now().ayah, now().playing), (2, false));
  });

  test(
    'a range of 2–3 twice: plays the range, then again, then stops',
    () async {
      await plan(18, 2, 3, range: 2);
      expect(audio.calls, isEmpty);
      expect((now().from, now().to, now().ayah), (2, 3, 2));
      expect(audio.urls, hasLength(2));
      audio.index.add(1);
      audio.completed.add(null); // first time through
      await _settle();
      expect(audio.calls, ['seek 0', 'play']);
      expect((now().ayah, now().rangeRound), (2, 2));
      audio.calls.clear();
      audio.index.add(0);
      audio.index.add(1);
      audio.completed.add(null); // second time: stop
      await _settle();
      expect(audio.calls, ['pause', 'seek 0']);
      expect((now().playing, now().rangeRound), (false, 1));
    },
  );

  test('a range without end keeps going', () async {
    await plan(18, 2, 3, range: 0);
    for (var i = 0; i < 5; i++) {
      audio.index.add(1);
      audio.completed.add(null);
      await _settle();
      audio.index.add(0);
    }
    expect(now().rangeRound, 6);
    expect(audio.calls, isNot(contains('pause')));
  });

  test(
    'one ayah (tajweed example): plays it, stops, and can play again',
    () async {
      await player().playAyah(1, 2);
      expect(audio.calls, ['load 1 @0', 'speed 1.0', 'play']);
      expect(now().ayah, 2);
      audio.calls.clear();
      audio.completed.add(null);
      await _settle();
      expect(audio.calls, ['pause', 'seek 0']);
      expect(now().playing, isFalse);
      audio.calls.clear();
      await player().toggle();
      expect(audio.calls, ['play']);
    },
  );

  test('a repeated last ayah plays again before stopping', () async {
    await plan(18, 10, 10, ayah: 3);
    audio.completed.add(null);
    await _settle();
    expect(audio.calls, ['seek 0', 'play']);
    expect(now().ayahRound, 2);
  });

  test('next moves one repeating ayah along; a range stays in it', () async {
    await plan(18, 5, 5, ayah: 3);
    await player().next();
    expect((now().from, now().to, now().ayah), (6, 6, 6));
    expect(now().ayahTimes, 3);
    await plan(18, 5, 6);
    await player().next();
    await player().next();
    expect(now().ayah, 6);
  });

  test('cue moves to an ayah paused; Play continues from it', () async {
    await player().playFrom(18, 10);
    audio.calls.clear();
    await player().cue(3);
    expect(audio.calls, ['pause', 'seek 2']);
    expect(now().ayah, 3);
    audio.calls.clear();
    await player().toggle();
    expect(audio.calls, ['play']);
  });

  group('waqf', () {
    setUp(() {
      final prefs = c.read(sharedPreferencesProvider);
      c.dispose();
      c = ProviderContainer(
        overrides: [
          quranDbProvider.overrideWithValue(db),
          ayahAudioProvider.overrideWithValue(audio),
          sharedPreferencesProvider.overrideWithValue(prefs),
          // Every ayah in two pieces, cut at 3 s.
          waqfPiecesProvider.overrideWithValue(
            (_, _, from, to) async => {
              for (var id = from; id <= to; id++)
                id: const [(start: 0, end: 3000), (start: 3100, end: null)],
            },
          ),
        ],
      );
      c.read(quranPlayerProvider);
    });

    test('pieces each play their times, then the ayah goes on', () async {
      await plan(1, 2, 3, waqf: true, waqfTimes: 2, allowed: true);
      expect(audio.clips, hasLength(4));
      expect(audio.clips[0].end, const Duration(seconds: 3));
      expect((now().piece, now().pieces), (0, 2));
      audio.index.add(1); // piece 1 once
      expect(audio.calls, ['seek 0']);
      audio.index.add(0);
      audio.index.add(1); // twice: piece 2
      expect((now().ayah, now().piece, now().pieceRound), (2, 1, 1));
      audio.calls.clear();
      audio.index.add(2); // piece 2 once
      expect(audio.calls, ['seek 1']);
      audio.index.add(1);
      audio.index.add(2); // twice: next ayah
      expect((now().ayah, now().piece), (3, 0));
    });

    test('a repeated ayah plays whole after its pieces', () async {
      await plan(1, 2, 2, ayah: 2, waqf: true, waqfTimes: 2, allowed: true);
      audio.index.add(1);
      audio.index.add(0);
      audio.index.add(1); // piece 1 twice
      audio.completed.add(null); // piece 2 once
      await _settle();
      expect(now().pieceRound, 2);
      audio.calls.clear();
      audio.index.add(1);
      audio.completed.add(null); // piece 2 twice: the ayah again, whole
      await _settle();
      expect(audio.calls, ['seek 0', 'play']);
      expect((now().ayahRound, now().piece), (2, 0));
      audio.calls.clear();
      audio.index.add(1); // straight on to piece 2
      expect(audio.calls, isEmpty);
      expect(now().piece, 1);
    });

    test('only from the ayah-by-ayah screen', () async {
      await plan(1, 2, 3, waqf: true, waqfTimes: 2);
      expect(audio.clips, hasLength(2));
    });
  });
}

/// Lets the player's async steps (pause, seek) finish.
Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}
