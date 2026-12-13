import 'package:tadabr/data/sync/sync_api.dart';
import 'package:tadabr/data/sync/sync_store.dart';

/// The Worker's rules: newest change wins; every save gets the next number.
class FakeServer implements SyncApi {
  final docs = <String, (RemoteDoc, int)>{};
  var seq = 0;

  /// No network: every call fails.
  var offline = false;

  @override
  Future<(String, String)> signIn(String idToken) async => ('t', 'A');

  @override
  Future<void> deleteAccount(String token) async => docs.clear();

  @override
  Future<SyncPage> sync(
    String token, {
    required String device,
    required int cursor,
    List<SyncChange> changes = const [],
  }) async {
    if (offline) throw const SyncException();
    for (final c in changes) {
      final id = '${c.t}\u0000${c.k}';
      final old = docs[id];
      seq++;
      if (old != null && old.$1.u > c.u) continue;
      docs[id] = ((t: c.t, k: c.k, d: c.d, u: c.u, device: device), seq);
    }
    final after = docs.values.where((e) => e.$2 > cursor).toList()
      ..sort((a, b) => a.$2 - b.$2);
    final page = after.take(3).toList(); // small pages, to test paging
    return (
      cursor: page.isEmpty ? cursor : page.last.$2,
      more: after.length > 3,
      changes: [for (final e in page) e.$1],
    );
  }
}
