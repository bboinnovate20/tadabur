/// The model runs one take at a time, for the whole app. The lane owns that
/// take: opening and closing run one after another, a take left open is closed
/// before the next opens, and a take nobody waits for any more (its screen was
/// left while it opened) is closed instead of staying open.
class TakeLane<S extends Object> {
  TakeLane({
    required this.close,
    this.closeTimeout = const Duration(seconds: 5),
  });

  final Future<void> Function(S take) close;

  /// A close that hangs must not block every later take.
  final Duration closeTimeout;

  S? _live;
  Future<void> _last = Future.value();

  Future<T> _run<T>(Future<T> Function() job) {
    final done = _last.then((_) => job());
    _last = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  Future<void> _close(S take) async {
    try {
      await close(take).timeout(closeTimeout);
    } on Object {
      // Already over, or the next open says what is wrong.
    }
  }

  /// The new take, or null when [wanted] no longer holds.
  Future<S?> open(
    Future<S> Function() opener, {
    required bool Function() wanted,
  }) => _run(() async {
    if (!wanted()) return null;
    final old = _live;
    _live = null;
    if (old != null) await _close(old);
    final take = await opener();
    if (!wanted()) {
      await _close(take);
      return null;
    }
    return _live = take;
  });

  /// Throws [take] away, unless it is already over.
  Future<void> cancel(S take) => _run(() async {
    if (!identical(_live, take)) return;
    _live = null;
    await _close(take);
  });

  /// [take] ended by itself.
  void ended(S take) {
    if (identical(_live, take)) _live = null;
  }
}
