import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/tadabr_button.dart';
import '../../data/sync/account.dart';
import '../../data/sync/sync_api.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import '../quran/quran_sheet.dart';

/// Signed out: the sign-in sheet; signed in: the account (sync, sign out,
/// delete synced data).
Future<void> showAccountSheet(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  final signedIn = ref.read(accountProvider).signedIn;
  return showQuranSheet<void>(
    context: context,
    title: signedIn ? l.accountTitle : l.accountKeepTitle,
    action: signedIn ? l.readerDone : null,
    builder: (_) => signedIn ? const _Account() : const _SignIn(),
  );
}

/// After onboarding, once: offers to sign in (Not now keeps everything on
/// the phone; sign-in stays one tap away on Home).
void offerSignInOnce(BuildContext context, WidgetRef ref) {
  if (!syncConfigured || ref.read(accountProvider).signedIn) return;
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(AccountNotifier.offeredKey) ?? false) return;
  unawaited(prefs.setBool(AccountNotifier.offeredKey, true));
  unawaited(showAccountSheet(context, ref));
}

/// Why the sync sheet opens: the first goal set, or the first bookmark.
enum SyncNudge { goals, bookmarks, athar, week }

/// Whether sign-in reminders are shown (off in most widget tests).
final syncNudgesProvider = Provider<bool>((_) => true);

/// Signed out, the first time a goal is set, a bookmark saved or a habit
/// moved to Athar, and on Home at most once a week: says it is only on this
/// phone and offers sign-in. Returns false when it wasn't shown.
Future<bool> offerSyncOnce(
  BuildContext context,
  WidgetRef ref,
  SyncNudge why,
) async {
  if (!ref.read(syncNudgesProvider) || ref.read(accountProvider).signedIn) {
    return false;
  }
  final prefs = ref.read(sharedPreferencesProvider);
  final key = 'sync.nudged.${why.name}';
  if (why == SyncNudge.week) {
    final today = dayOf(ref.read(clockProvider)());
    final last = DateTime.tryParse(prefs.getString(key) ?? '');
    if (last != null && today.difference(last).inDays < 7) return false;
    await prefs.setString(key, dayKey(today));
  } else {
    if (prefs.getBool(key) ?? false) return false;
    await prefs.setBool(key, true);
  }
  if (!context.mounted) return false;
  await showSyncSheet(context, why);
  return true;
}

/// The sign-in sheet, for [why].
Future<void> showSyncSheet(BuildContext context, SyncNudge why) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.tokens.color.bg,
      builder: (_) => _SyncSheet(why: why),
    );

class _SyncSheet extends ConsumerStatefulWidget {
  const _SyncSheet({required this.why});
  final SyncNudge why;

  @override
  ConsumerState<_SyncSheet> createState() => _SyncSheetState();
}

class _SyncSheetState extends ConsumerState<_SyncSheet> {
  var _busy = false;
  var _failed = false;
  var _soon = false;

  Future<void> _go() async {
    // Sign-in isn't set up in this build yet.
    if (!syncConfigured) {
      setState(() => _soon = true);
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final done = await ref.read(accountProvider.notifier).signIn();
      if (done && mounted) Navigator.of(context).pop();
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.viewPaddingOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.hero1, c.hero2],
                  ),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: c.onhero,
                  size: 36,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: IconButton(
                  tooltip: l.syncNudgeClose,
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(backgroundColor: c.surface),
                  icon: Icon(Icons.close_rounded, color: c.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l.syncNudgeTitle,
            textAlign: TextAlign.center,
            style: t.text.displayM.copyWith(color: c.ink),
          ),
          const SizedBox(height: 10),
          Text(
            switch (widget.why) {
              SyncNudge.goals => l.syncNudgeGoals,
              SyncNudge.bookmarks => l.syncNudgeBookmarks,
              SyncNudge.athar || SyncNudge.week => l.syncNudgeAll,
            },
            textAlign: TextAlign.center,
            style: t.text.bodyL.copyWith(color: c.muted),
          ),
          if (_failed || _soon) ...[
            const SizedBox(height: 8),
            Text(
              _soon ? l.accountSoon : l.accountSignInFailed,
              textAlign: TextAlign.center,
              style: t.text.bodyM.copyWith(
                color: _soon ? c.muted : const Color(0xFFD64545),
              ),
            ),
          ],
          const SizedBox(height: 28),
          TadabrButton(
            label: l.accountGoogle,
            icon: const GoogleLogo(),
            kind: TadabrButtonKind.secondary,
            onPressed: _busy ? null : _go,
          ),
        ],
      ),
    );
  }
}

class _SignIn extends ConsumerStatefulWidget {
  const _SignIn();

  @override
  ConsumerState<_SignIn> createState() => _SignInState();
}

class _SignInState extends ConsumerState<_SignIn> {
  var _busy = false;
  var _failed = false;

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final done = await ref.read(accountProvider.notifier).signIn();
      if (done && mounted) Navigator.of(context).pop();
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(l.accountKeepBody, style: t.text.bodyL.copyWith(color: c.muted)),
          if (_failed)
            Text(
              l.accountSignInFailed,
              style: t.text.bodyM.copyWith(color: const Color(0xFFD64545)),
            ),
          const SizedBox(height: 4),
          TadabrButton(
            label: l.accountGoogle,
            icon: const GoogleLogo(),
            kind: TadabrButtonKind.secondary,
            onPressed: _busy ? null : _go,
          ),
          TadabrButton(
            label: l.accountNotNow,
            kind: TadabrButtonKind.text,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _Account extends ConsumerWidget {
  const _Account();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final a = ref.watch(accountProvider);
    final status = switch (a.status) {
      SyncStatus.syncing => l.accountSyncing,
      SyncStatus.failed => l.accountSyncFailed,
      SyncStatus.idle => a.syncedAt == null ? '' : l.accountSynced,
    };
    Future<void> delete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.accountDeleteTitle),
          content: Text(l.accountDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.accountDeleteConfirm),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      try {
        await ref.read(accountProvider.notifier).deleteSynced();
        if (context.mounted) Navigator.of(context).pop();
      } on Object {
        messenger?.showSnackBar(SnackBar(content: Text(l.accountSyncFailed)));
      }
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(a.name ?? '', style: t.text.labelL.copyWith(color: c.ink)),
          if (status.isNotEmpty)
            Text(status, style: t.text.bodyM.copyWith(color: c.muted)),
          const SizedBox(height: 4),
          TadabrButton(
            label: l.accountSyncNow,
            kind: TadabrButtonKind.secondary,
            onPressed: a.status == SyncStatus.syncing
                ? null
                : () => ref.read(accountProvider.notifier).syncNow(),
          ),
          TadabrButton(
            label: l.accountSignOut,
            kind: TadabrButtonKind.secondary,
            onPressed: () async {
              await ref.read(accountProvider.notifier).signOut();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
          TadabrButton(
            label: l.accountDelete,
            kind: TadabrButtonKind.text,
            textColor: const Color(0xFFD64545),
            onPressed: delete,
          ),
        ],
      ),
    );
  }
}

/// Google's "G", beside "Continue with Google" as Google's sign-in
/// branding asks.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons/google.png',
    width: 20,
    height: 20,
    excludeFromSemantics: true,
  );
}
