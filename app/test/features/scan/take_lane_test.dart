import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/features/scan/take_lane.dart';

/// Like the SDK: refuses a second take while one is open.
class _Model {
  Object? open;
  Completer<void>? gate;

  Future<Object> session() async {
    if (open != null) throw StateError('session_open');
    final s = open = Object();
    await gate?.future;
    return s;
  }

  Future<void> cancel(Object s) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (identical(open, s)) open = null;
  }
}

void main() {
  late _Model model;
  late TakeLane<Object> lane;
  setUp(() {
    model = _Model();
    lane = TakeLane(close: model.cancel);
  });

  test('a take left open is closed before the next opens', () async {
    await lane.open(model.session, wanted: () => true);
    final b = await lane.open(model.session, wanted: () => true);
    expect(b, same(model.open));
  });

  test('leaving while a take opens closes it; the next one opens', () async {
    var here = true;
    final gate = model.gate = Completer<void>();
    final a = lane.open(model.session, wanted: () => here);
    await pumpEventQueue();
    here = false;
    final b = lane.open(model.session, wanted: () => true);
    gate.complete();
    expect(await a, isNull);
    expect(await b, same(model.open));
  });

  test('the next take waits for a cancel still running', () async {
    final a = await lane.open(model.session, wanted: () => true);
    unawaited(lane.cancel(a!));
    expect(await lane.open(model.session, wanted: () => true), isNotNull);
  });

  test('a late cancel of an old take leaves the new one open', () async {
    final a = await lane.open(model.session, wanted: () => true);
    final b = await lane.open(model.session, wanted: () => true);
    await lane.cancel(a!);
    expect(model.open, same(b));
  });

  test('a failed open or a hanging close does not block the lane', () async {
    await expectLater(
      lane.open(() async => throw StateError('x'), wanted: () => true),
      throwsStateError,
    );
    final stuck = TakeLane<Object>(
      close: (_) => Completer<void>().future,
      closeTimeout: const Duration(milliseconds: 10),
    );
    await stuck.open(() async => 1, wanted: () => true);
    expect(await stuck.open(() async => 2, wanted: () => true), 2);
  });
}
