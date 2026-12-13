import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/sync/account.dart' show accountProvider;
import '../../data/sync/sync_api.dart' show syncConfigured;
import '../../l10n/generated/app_localizations.dart';
import '../account/account_sheet.dart' show SyncNudge, offerSyncOnce;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;

/// Signed out, bookmarks are kept on this phone: the first time one is saved,
/// the sync sheet offers sign-in (or, without sync, a short note says so). Signed in, they sync to the account (see
/// AccountNotifier), so there is no note.
const bookmarksNotedKey = 'bookmarks.localNoted';

/// Runs [toggle]; if it saved a bookmark and the note hasn't been shown,
/// shows it.
Future<void> toggleBookmarkWithNote(
  BuildContext context,
  WidgetRef ref,
  Future<bool> Function() toggle,
) async {
  final added = await toggle();
  final prefs = ref.read(sharedPreferencesProvider);
  if (!added || ref.read(accountProvider).signedIn) return;
  // With sync set up: the sheet that offers sign-in, once.
  if (!context.mounted) return;
  if (await offerSyncOnce(context, ref, SyncNudge.bookmarks)) return;
  if (syncConfigured) return;
  if (prefs.getBool(bookmarksNotedKey) ?? false) return;
  await prefs.setBool(bookmarksNotedKey, true);
  if (!context.mounted) return;
  final l = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.bookmark_rounded),
      title: Text(l.bookmarksLocalTitle),
      content: Text(l.bookmarksLocalBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.bookmarksLocalOk),
        ),
      ],
    ),
  );
}
