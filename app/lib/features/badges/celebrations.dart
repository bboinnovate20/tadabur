import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_sheet.dart' show SyncNudge, offerSyncOnce;
import '../athar/athar_screens.dart' show showQuranFinishedSheet;
import '../cards/cards.dart' show cardsProvider;
import '../goals/goals.dart'
    show goalProgressReadyProvider, khatmPagesProvider, quranFinishedProvider;
import '../goals/notifications.dart' show notificationsEnabledProvider;
import '../goals/reminder_options.dart' show offerFullScreenOnce;
import '../goals/today.dart';
import '../hadith/dua_of_the_day.dart';
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import 'badge_celebration.dart';
import 'badges.dart';

/// Sits on Home. While Home is the screen on top, it earns the badges the
/// records show and marks a habit completed: the first one ever earns Wafāʾ
/// with the full celebration; later ones say "Habit completed". A habit is
/// celebrated once a day, even if unticked and ticked again.
class Celebrations extends ConsumerStatefulWidget {
  const Celebrations({super.key});

  /// `day|key,key`: today's habits already celebrated.
  static const storageKey = 'habits.celebrated';

  @override
  ConsumerState<Celebrations> createState() => _CelebrationsState();
}

class _CelebrationsState extends ConsumerState<Celebrations> {
  var _busy = false;

  /// Home opens one thing by itself each time the app is opened.
  var _opened = false;
  var _askedFinish = false;

  /// A new day may have begun while the app was in the background.
  late final _life = AppLifecycleListener(
    onRestart: () => _opened = false,
    onResume: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready =
        ref.watch(goalProgressReadyProvider) &&
        ref.watch(cardsProvider).hasValue &&
        ref.watch(khatmPagesProvider).hasValue;
    ref
      ..watch(quranFinishedProvider)
      ..watch(notificationsEnabledProvider);
    final done = ref.watch(doneTodayProvider);
    final earnable = ref.watch(earnableBadgesProvider);
    // Rebuilt when Home comes back on top.
    final onTop =
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        TickerMode.valuesOf(context).enabled;
    if (ready && onTop && !_busy) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _check(done, earnable),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _check(Set<String> done, Set<BadgeId> earnable) async {
    if (!mounted || _busy) return;
    // Only the first of these that is due; the others wait for the next time
    // the app is opened. Signed out: the first time on Home, then weekly.
    if (!_opened) {
      _busy = true;
      var opened = await offerSyncOnce(context, ref, SyncNudge.week);
      if (!opened && mounted) opened = await showDuaOfDayOnce(context, ref);
      if (!opened && mounted) opened = await offerFullScreenOnce(context, ref);
      _opened = opened;
      _busy = false;
    }
    if (!mounted) return;
    final badges = ref.read(badgesProvider.notifier);
    final prefs = ref.read(sharedPreferencesProvider);
    final today = dayKey(dayOf(ref.read(clockProvider)()));

    // Badges from the records. The intention's was shown in onboarding.
    BadgeId? celebrate;
    for (final b in BadgeId.values) {
      if (!earnable.contains(b) || !badges.earn(b)) continue;
      if (b == BadgeId.niyyah) {
        badges.seen(b);
      } else {
        celebrate = b; // The last in order is the biggest.
      }
    }

    // Habits completed since the last look.
    final raw = prefs.getString(Celebrations.storageKey);
    final first = raw == null;
    final parts = (raw ?? '').split('|');
    final seen = parts.length == 2 && parts[0] == today
        ? parts[1].split(',').where((k) => k.isNotEmpty).toSet()
        : <String>{};
    final fresh = done.difference(seen);
    var habit = false;
    if (fresh.isNotEmpty) {
      await prefs.setString(
        Celebrations.storageKey,
        '$today|${{...seen, ...fresh}.join(',')}',
      );
      // The first look after an update counts what is already done quietly.
      if (!first) {
        if (badges.earn(BadgeId.wafa)) {
          celebrate = BadgeId.wafa;
          habit = true;
        } else if (celebrate == null && mounted) {
          showHabitDone(context);
        }
      }
    } else if (first) {
      await prefs.setString(Celebrations.storageKey, '$today|');
    }

    final finished = ref.read(quranFinishedProvider) && !_askedFinish;
    if (celebrate != null && mounted) {
      _busy = true;
      await showBadgeCelebration(context, celebrate, habit: habit);
      _busy = false;
    }
    if (finished && mounted) {
      // The Quran goal read to the end: start again or add it to Athar.
      // Asked again next time the app opens if closed without a choice.
      _askedFinish = true;
      _busy = true;
      await showQuranFinishedSheet(context, ref);
      _busy = false;
    }
  }
}
