import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;

import 'sync_store.dart';

/// The sync Worker (server/sync). Empty until the app is run with
/// `--dart-define-from-file=sync.json`; then sign-in is offered.
const syncUrl = String.fromEnvironment('TADABR_SYNC_URL');

/// Google sign-in (Firebase project tadaburr): the Web OAuth client, which
/// Google's ID tokens are issued for so Firebase can accept them. Not a
/// secret: it is in google-services.json too.
const googleServerClientId =
    '1017542101102-deb7vjamg4lfpt41qa5qmjsm06vjivsn.apps.googleusercontent.com';

/// Whether sign-in and sync are set up in this build.
const syncConfigured = syncUrl != '';

class SyncException implements Exception {
  const SyncException({this.signedOut = false});

  /// The session is no longer valid: sign in again.
  final bool signedOut;
}

/// One round with the server: its answer to a push and a pull.
typedef SyncPage = ({int cursor, bool more, List<RemoteDoc> changes});

abstract interface class SyncApi {
  /// Exchanges a Firebase ID token for a session: (token, name).
  Future<(String, String)> signIn(String idToken);

  /// Sends [changes] and returns what changed after [cursor].
  Future<SyncPage> sync(
    String token, {
    required String device,
    required int cursor,
    List<SyncChange> changes,
  });

  /// Removes the account and everything synced to it.
  Future<void> deleteAccount(String token);
}

class HttpSyncApi implements SyncApi {
  HttpSyncApi(this.base);
  final String base;

  @override
  Future<(String, String)> signIn(String idToken) async {
    final (status, body) = await _request(
      'POST',
      '/v1/auth/google',
      body: {'idToken': idToken},
    );
    if (status != 200) throw const SyncException();
    final j = jsonDecode(body) as Map<String, Object?>;
    return (j['token']! as String, (j['name'] as String?) ?? '');
  }

  @override
  Future<SyncPage> sync(
    String token, {
    required String device,
    required int cursor,
    List<SyncChange> changes = const [],
  }) async {
    final (status, body) = await _request(
      'POST',
      '/v1/sync',
      token: token,
      body: {
        'device': device,
        'cursor': cursor,
        'changes': [
          for (final c in changes)
            {
              't': c.t,
              'k': c.k,
              'u': c.u,
              if (c.d == null) 'x': true else 'd': c.d,
            },
        ],
      },
    );
    if (status == 401) throw const SyncException(signedOut: true);
    if (status != 200) throw const SyncException();
    final j = jsonDecode(body) as Map<String, Object?>;
    return (
      cursor: (j['cursor']! as num).toInt(),
      more: j['more'] == true,
      changes: [
        for (final c in (j['changes']! as List).cast<Map<String, Object?>>())
          (
            t: c['t']! as String,
            k: c['k']! as String,
            d: c['x'] == true ? null : (c['d']! as Map).cast<String, Object?>(),
            u: (c['u']! as num).toInt(),
            device: (c['v'] as String?) ?? '',
          ),
      ],
    );
  }

  @override
  Future<void> deleteAccount(String token) async {
    final (status, _) = await _request('DELETE', '/v1/account', token: token);
    if (status == 401) throw const SyncException(signedOut: true);
    if (status != 204 && status != 200) throw const SyncException();
  }

  Future<(int, String)> _request(
    String method,
    String path, {
    String? token,
    Object? body,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.openUrl(method, Uri.parse('$base$path'));
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (token != null) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(body));
      }
      final res = await req.close().timeout(const Duration(seconds: 30));
      return (res.statusCode, await res.transform(utf8.decoder).join());
    } on SocketException {
      throw const SyncException();
    } on TimeoutException {
      throw const SyncException();
    } on HttpException {
      throw const SyncException();
    } finally {
      client.close();
    }
  }
}

/// One sync: on a phone's first sync with an account, the account's data is
/// taken first (it wins over the phone's fresh defaults); then this phone's
/// changes are sent, then everything new from other phones is applied.
/// Returns whether a setting changed.
Future<bool> runSync({
  required SyncApi api,
  required SyncStore store,
  required String token,
  required int cursor,
  required bool first,
  required int Function() now,
  required void Function(int cursor) saveCursor,
}) async {
  var prefsChanged = false;
  var pulled = 0;
  var at = cursor;
  Future<void> pullAll() async {
    while (true) {
      final page = await api.sync(token, device: store.device, cursor: at);
      pulled += page.changes.length;
      for (final t in SyncStore.tables) {
        for (final doc in page.changes.where((d) => d.t == t)) {
          prefsChanged |= await store.apply(doc, force: first);
        }
      }
      at = page.cursor;
      saveCursor(at);
      if (!page.more) return;
    }
  }

  if (first) {
    await pullAll();
    if (pulled > 0) await store.dropDefaults();
  }
  first = false;
  final changes = await store.changes(now());
  for (var i = 0; i < changes.length; i += 500) {
    final chunk = changes.sublist(i, min(i + 500, changes.length));
    // What comes back with a push is pulled again below, after every change
    // here is sent (so none is overwritten before it goes).
    await api.sync(token, device: store.device, cursor: at, changes: chunk);
    await store.markPushed(chunk);
  }
  await pullAll();
  return prefsChanged;
}
