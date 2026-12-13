import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../features/goals/goal_session.dart' show firstReadingProvider;
import '../../features/goals/goals.dart' show goalsProvider;
import '../../features/goals/reminders.dart' show remindersProvider;
import '../../features/home/home_state.dart' show activityProvider;
import '../../features/memorise/memorise_screen.dart'
    show memoriseMethodProvider;
import '../../features/onboarding/onboarding_state.dart'
    show onboardingProvider, sharedPreferencesProvider;
import '../../firebase_options.dart';
import '../user/user_providers.dart';
import 'sync_api.dart';
import 'sync_store.dart';

enum SyncStatus { idle, syncing, failed }

/// Signed in or not, and how the last sync went.
class Account {
  const Account({this.name, this.status = SyncStatus.idle, this.syncedAt});

  /// The Google account's name; null when signed out.
  final String? name;
  final SyncStatus status;
  final DateTime? syncedAt;

  bool get signedIn => name != null;

  Account copyWith({SyncStatus? status, DateTime? syncedAt}) => Account(
    name: name,
    status: status ?? this.status,
    syncedAt: syncedAt ?? this.syncedAt,
  );
}

/// Sign-in with Google through Firebase Authentication, behind an interface
/// for tests.
abstract interface class GoogleAuth {
  /// A Firebase ID token for the Google account, or null if the person
  /// closed the sign-in.
  Future<String?> idToken();
  Future<void> signOut();
}

/// Google's account picker gives a Google ID token; Firebase signs in with
/// it and gives its own ID token, which the sync Worker checks.
class PlatformGoogleAuth implements GoogleAuth {
  Future<void>? _ready;

  Future<void> _init() => _ready ??= GoogleSignIn.instance.initialize(
    clientId: Platform.isIOS
        ? DefaultFirebaseOptions.currentPlatform.iosClientId
        : null,
    serverClientId: googleServerClientId,
  );

  @override
  Future<String?> idToken() async {
    await _init();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw const SyncException();
    }
    try {
      final signedIn = await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.authentication.idToken),
      );
      return await signedIn.user?.getIdToken();
    } on FirebaseAuthException {
      throw const SyncException();
    }
  }

  @override
  Future<void> signOut() async {
    await _init();
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
  }
}

/// Where the session token is kept (the phone's secure storage).
abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureSessionStore implements SessionStore {
  static const _key = 'sync.session';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  @override
  Future<void> clear() => _storage.delete(key: _key);
}

final syncApiProvider = Provider<SyncApi>((ref) => HttpSyncApi(syncUrl));
final googleAuthProvider = Provider<GoogleAuth>((ref) => PlatformGoogleAuth());
final sessionStoreProvider = Provider<SessionStore>(
  (ref) => SecureSessionStore(),
);

/// The account and syncing. The phone keeps working the same signed out;
/// signed in, its data is sent to the account and other phones' changes come
/// back: when the app opens or comes back, a few seconds after a change, and
/// again a minute after a failed try (no network).
class AccountNotifier extends Notifier<Account> {
  static const nameKey = 'sync.name';
  static const cursorKey = 'sync.cursor';
  static const firstKey = 'sync.firstDone';
  static const deviceKey = 'sync.device';

  /// Whether the sign-in sheet was offered after onboarding.
  static const offeredKey = 'sync.offered';

  Timer? _soon;
  var _running = false;
  var _again = false;

  @override
  Account build() {
    final name = ref.read(sharedPreferencesProvider).getString(nameKey);
    if (name != null) _watch();
    return Account(name: name);
  }

  void _watch() {
    final db = ref.read(userDbProvider);
    final changes = db.tableUpdates().listen((_) => _schedule());
    final life = AppLifecycleListener(onResume: () => unawaited(syncNow()));
    ref.onDispose(() {
      unawaited(changes.cancel());
      life.dispose();
      _soon?.cancel();
    });
    Future.microtask(syncNow);
  }

  void _schedule([Duration after = const Duration(seconds: 5)]) {
    _soon?.cancel();
    _soon = Timer(after, () => unawaited(syncNow()));
  }

  String _device() {
    final prefs = ref.read(sharedPreferencesProvider);
    final known = prefs.getString(deviceKey);
    if (known != null) return known;
    final rnd = Random.secure();
    final id =
        'p-${List.generate(20, (_) => rnd.nextInt(36).toRadixString(36)).join()}';
    unawaited(prefs.setString(deviceKey, id));
    return id;
  }

  /// Signs in with Google and makes the first sync. False if the person
  /// closed Google's sign-in; throws [SyncException] if it failed.
  Future<bool> signIn() async {
    final idToken = await ref.read(googleAuthProvider).idToken();
    if (idToken == null) return false;
    final (token, name) = await ref.read(syncApiProvider).signIn(idToken);
    await ref.read(sessionStoreProvider).write(token);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(nameKey, name);
    await prefs.remove(cursorKey);
    await prefs.remove(firstKey);
    ref.invalidateSelf();
    return true;
  }

  /// Signs out: the phone keeps its data; the account keeps its copy.
  Future<void> signOut() async {
    _soon?.cancel();
    await ref.read(sessionStoreProvider).clear();
    final prefs = ref.read(sharedPreferencesProvider);
    for (final k in [nameKey, cursorKey, firstKey]) {
      await prefs.remove(k);
    }
    await SyncStore(ref.read(userDbProvider), prefs, _device()).reset();
    try {
      await ref.read(googleAuthProvider).signOut();
    } on Object {
      // Signed out here either way.
    }
    ref.invalidateSelf();
  }

  /// Deletes everything synced to the account, then signs out. The phone
  /// keeps its own data.
  Future<void> deleteSynced() async {
    final token = await ref.read(sessionStoreProvider).read();
    if (token != null) await ref.read(syncApiProvider).deleteAccount(token);
    await signOut();
  }

  Future<void> syncNow() async {
    if (!state.signedIn) return;
    if (_running) {
      _again = true;
      return;
    }
    final token = await ref.read(sessionStoreProvider).read();
    if (token == null) return;
    _running = true;
    state = state.copyWith(status: SyncStatus.syncing);
    final prefs = ref.read(sharedPreferencesProvider);
    try {
      final first = prefs.getBool(firstKey) != true;
      final prefsChanged = await runSync(
        api: ref.read(syncApiProvider),
        store: SyncStore(ref.read(userDbProvider), prefs, _device()),
        token: token,
        cursor: prefs.getInt(cursorKey) ?? 0,
        first: first,
        now: () => DateTime.now().millisecondsSinceEpoch,
        saveCursor: (c) => unawaited(prefs.setInt(cursorKey, c)),
      );
      await prefs.setBool(firstKey, true);
      if (prefsChanged || first) _reloadSettings();
      state = state.copyWith(status: SyncStatus.idle, syncedAt: DateTime.now());
    } on SyncException catch (e) {
      if (e.signedOut) {
        _running = false;
        await signOut();
        return;
      }
      state = state.copyWith(status: SyncStatus.failed);
      _schedule(const Duration(minutes: 1));
    } finally {
      _running = false;
    }
    if (_again) {
      _again = false;
      _schedule(const Duration(seconds: 1));
    }
  }

  /// Settings came from the account: the screens read them again.
  void _reloadSettings() {
    ref
      ..invalidate(onboardingProvider)
      ..invalidate(activityProvider)
      ..invalidate(firstReadingProvider)
      ..invalidate(memoriseMethodProvider)
      ..invalidate(goalsProvider)
      ..invalidate(remindersProvider);
  }
}

final accountProvider = NotifierProvider<AccountNotifier, Account>(
  AccountNotifier.new,
);
