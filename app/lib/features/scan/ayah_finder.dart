/// Which ayat a recitation was, from what the model heard.
///
/// Quran Lab's SDK hears a recitation and reports the sounds it heard (unit
/// ids, in order); it does not say which ayah they were. This finds that, so
/// Scan can show the ayah and report the range back with
/// `session.reportRecited` (one search per take). It never judges the
/// recitation: a mistake only lowers the match, it is never shown.
///
/// Every ayah's expected units (from `model.reference.units`) are cut into
/// overlapping runs of [run] units, word bars dropped. A take is cut the same
/// way. An ayah counts as recited when enough of its runs were heard; the
/// answer is the best ayah and the counted ayat next to it in the same surah.
class AyahFinder {
  AyahFinder(Map<(int, int), List<int>> units) {
    for (final MapEntry(key: ref, value: u) in units.entries) {
      final runs = _runs(u);
      _total[ref] = runs.length;
      for (final r in runs) {
        (_index[r] ??= {}).add(ref);
      }
    }
  }

  /// Units per run: long enough that a run rarely repeats across the Quran,
  /// short enough that a misheard unit spoils few runs.
  static const run = 4;

  final _index = <int, Set<(int, int)>>{};
  final _total = <(int, int), int>{};

  static int _key(List<int> u, int i) {
    var k = 17;
    for (var j = i; j < i + run; j++) {
      k = 0x1fffffff & (k * 1000003 + u[j]);
    }
    return k;
  }

  static Set<int> _runs(List<int> u) => {
    for (var i = 0; i + run <= u.length; i++) _key(u, i),
  };

  /// The ayat recited in [heard] (unit ids, word bars and blanks already
  /// removed), or null when nothing matches well enough.
  AyahRange? find(List<int> heard) {
    final runs = _runs(heard);
    if (runs.isEmpty) return null;
    final hits = <(int, int), int>{};
    for (final r in runs) {
      for (final ref in _index[r] ?? const <(int, int)>{}) {
        hits[ref] = (hits[ref] ?? 0) + 1;
      }
    }
    bool counted((int, int) ref) {
      final n = hits[ref] ?? 0;
      final total = _total[ref] ?? 0;
      if (total == 0) return false;
      // A third of the ayah's runs (a misheard unit spoils up to [run] of
      // them), or, for a part of a long ayah, of what was heard. Very short
      // ayat need all their runs.
      final need = total <= 2
          ? total
          : (total < runs.length ? total : runs.length) * 0.35;
      return n >= 2 && n >= need;
    }

    (int, int)? best;
    var bestScore = 0.0;
    hits.forEach((ref, n) {
      if (!counted(ref)) return;
      final score = n / _total[ref]!;
      if (best == null ||
          n > hits[best]! ||
          (n == hits[best]! && score > bestScore)) {
        best = ref;
        bestScore = score;
      }
    });
    final b = best;
    if (b == null) return null;
    var from = b.$2, to = b.$2;
    while (counted((b.$1, from - 1))) {
      from--;
    }
    while (counted((b.$1, to + 1))) {
      to++;
    }
    return (surah: b.$1, from: from, to: to);
  }
}

typedef AyahRange = ({int surah, int from, int to});
