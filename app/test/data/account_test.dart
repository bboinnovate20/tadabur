import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/sync/account.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

import '../helpers/fake_sync_server.dart';

class FakeGoogle implements GoogleAuth {
  String? next = 'google-id-token';
  var signedOut = false;
  @override
  Future<String?> idToken() async => next;
  @override
  Future<void> signOut() async => signedOut = true;
}

class MemorySession implements SessionStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String t) async => token = t;
  @override
  Future<void> clear() async => token = null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, UserDb, FakeServer, FakeGoogle, MemorySession)>
  make() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = UserDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final server = FakeServer();
    final google = FakeGoogle();
    final session = MemorySession();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        userDbProvider.overrideWithValue(db),
        syncApiProvider.overrideWithValue(server),
        googleAuthProvider.overrideWithValue(google),
        sessionStoreProvider.overrideWithValue(session),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    return (c, db, server, google, session);
  }

  test('sign in, sync, sign out', () async {
    final (c, db, server, google, session) = await make();
    c.listen(accountProvider, (_, _) {});
    await toggleAyahBookmark(db, 12);
    expect(c.read(accountProvider).signedIn, isFalse);

    // Closing Google's sheet signs nobody in.
    google.next = null;
    expect(await c.read(accountProvider.notifier).signIn(), isFalse);
    expect(c.read(accountProvider).signedIn, isFalse);

    google.next = 'google-id-token';
    expect(await c.read(accountProvider.notifier).signIn(), isTrue);
    expect(c.read(accountProvider).name, 'A');
    expect(session.token, 't');
    await c.read(accountProvider.notifier).syncNow();
    expect(c.read(accountProvider).status, SyncStatus.idle);
    expect(server.docs.keys.any((k) => k.startsWith('bookmark')), isTrue);

    await c.read(accountProvider.notifier).signOut();
    expect(c.read(accountProvider).signedIn, isFalse);
    expect(session.token, isNull);
    expect(google.signedOut, isTrue);
    // The phone keeps its bookmark.
    expect(await db.select(db.bookmarks).get(), hasLength(1));
  });

  test('a failed sync is shown and tried again later', () async {
    final (c, db, server, google, session) = await make();
    c.listen(accountProvider, (_, _) {});
    await c.read(accountProvider.notifier).signIn();
    server.offline = true;
    await c.read(accountProvider.notifier).syncNow();
    expect(c.read(accountProvider).status, SyncStatus.failed);
    server.offline = false;
    await c.read(accountProvider.notifier).syncNow();
    expect(c.read(accountProvider).status, SyncStatus.idle);
  });

  test('deleting synced data empties the account and signs out', () async {
    final (c, db, server, google, session) = await make();
    c.listen(accountProvider, (_, _) {});
    await toggleAyahBookmark(db, 3);
    await c.read(accountProvider.notifier).signIn();
    await c.read(accountProvider.notifier).syncNow();
    expect(server.docs, isNotEmpty);
    await c.read(accountProvider.notifier).deleteSynced();
    expect(server.docs, isEmpty);
    expect(c.read(accountProvider).signedIn, isFalse);
  });
}
