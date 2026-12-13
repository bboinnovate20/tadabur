import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../data/sync/account.dart' show accountProvider;
import '../../data/sync/sync_api.dart' show syncConfigured;
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../native/android_bridge.dart';
import '../account/account_sheet.dart';
import '../athar/athar_screens.dart' show AtharMark;
import '../badges/badges.dart';
import '../goals/goals.dart';
import '../home/home_screen.dart' show homeTabBarSpace;
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import '../home_widgets/widgets_sheet.dart' show showWidgetsSheet;
import '../lookback/lookback_screens.dart' show LookbackCard;
import '../onboarding/onboarding_state.dart';
import 'profile_widgets.dart';
import 'stats.dart';

/// The Profile tab: who, the streak (opening Progress), Community and the
/// account. Goals are on Routine.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.viewPaddingOf(context);
    final name = ref.watch(onboardingProvider).name.trim();
    final account = ref.watch(accountProvider);
    final streaks = ref.watch(streaksProvider);
    final earned = ref.watch(badgesProvider).earned;
    final newest = earned.isEmpty
        ? null
        : earned.entries
              .reduce((a, b) => a.value.compareTo(b.value) >= 0 ? a : b)
              .key;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The header stays put; only what is under it scrolls.
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.space.gutter,
              pad.top + t.space.m,
              t.space.gutter,
              12,
            ),
            child: Row(
              spacing: 14,
              children: [
                _Avatar(name: name),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        name.isEmpty ? l.tabProfile : name,
                        style: t.text.displayM.copyWith(color: c.ink),
                      ),
                      if (account.signedIn)
                        Text(
                          account.name!,
                          style: t.text.caption.copyWith(color: c.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                t.space.gutter,
                12,
                t.space.gutter,
                pad.bottom + homeTabBarSpace,
              ),
              children: [
                // Signed out: everything is on this phone only.
                if (!account.signedIn) ...[
                  const _GuestCard(),
                  const SizedBox(height: 12),
                ],
                StatCard(
                  onTap: () => context.push('/progress'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      StatTitle(
                        l.profileProgress,
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: c.muted,
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: BigNumber(
                              value: '${streaks.current}',
                              caption: l.progressStreak,
                            ),
                          ),
                          Text(
                            l.profileBestStreak(streaks.best),
                            style: t.text.labelM.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                      const _WeekBars(),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const LookbackCard(toList: true),
                const SizedBox(height: 12),
                _Row(
                  // The newest badge earned, or the first one to earn.
                  leading: Image.asset(
                    newest?.image(earned: true) ??
                        BadgeId.niyyah.image(earned: false),
                    width: 36,
                    height: 36,
                    excludeFromSemantics: true,
                  ),
                  title: l.badgesTitle,
                  onTap: () => context.push('/badges'),
                ),
                const SizedBox(height: 12),
                _Row(
                  leading: const AtharMark(size: 34),
                  title: l.atharTitle,
                  onTap: () => context.push('/athar'),
                ),
                const SizedBox(height: 12),
                _Row(
                  leading: Image.asset(
                    'assets/home/tab_community.png',
                    width: 32,
                    height: 32,
                    excludeFromSemantics: true,
                  ),
                  title: l.tabCommunity,
                  onTap: () => context.push('/community'),
                ),
                if (AndroidBridge.available) ...[
                  const SizedBox(height: 12),
                  _Row(
                    leading: Icon(
                      Icons.widgets_rounded,
                      color: c.accent,
                      size: 30,
                    ),
                    title: l.widgetsTitle,
                    onTap: () => showWidgetsSheet(context),
                  ),
                ],
                if (syncConfigured && account.signedIn) ...[
                  const SizedBox(height: 12),
                  _Row(
                    leading: Icon(
                      Icons.account_circle_rounded,
                      color: c.accent,
                      size: 30,
                    ),
                    title: l.accountTitle,
                    onTap: () => showAccountSheet(context, ref),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Atoms' guest card: a Guest pill, what is lost without an account, and
/// the sign-in sheet.
class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: c.ink,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              l.accountGuest,
              style: t.text.labelM.copyWith(color: c.bg),
            ),
          ),
          Text(l.syncNudgeAll, style: t.text.bodyM.copyWith(color: c.ink)),
          SizedBox(
            width: double.infinity,
            child: TadabrButton(
              label: l.accountContinue,
              kind: TadabrButtonKind.secondary,
              onPressed: () => showSyncSheet(context, SyncNudge.week),
            ),
          ),
        ],
      ),
    );
  }
}

/// The first letter of the name on the brand gradient.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [c.hero1, c.hero2]),
      ),
      child: name.isEmpty
          ? Image.asset(
              'assets/home/tab_profile.png',
              width: 36,
              height: 36,
              excludeFromSemantics: true,
            )
          : Text(
              name.characters.first.toUpperCase(),
              style: t.text.displayM.copyWith(color: c.onhero),
            ),
    );
  }
}

/// Pages read on each day of this week, Monday first.
class _WeekBars extends ConsumerWidget {
  const _WeekBars();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    final byDay = ref.watch(readingByDayProvider);
    final today = dayOf(ref.watch(clockProvider)());
    final monday = periodStart(GoalPer.week, today);
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    return DayBars(
      height: 56,
      highlightLast: false,
      values: [for (final d in days) byDay[dayKey(d)]?.pages ?? 0],
      labels: [
        for (final d in days)
          MaterialLocalizations.of(context).narrowWeekdays[d.weekday % 7],
      ],
      key: ValueKey(locale),
    );
  }
}

/// A plain row: an icon, a title and a chevron.
class _Row extends StatelessWidget {
  const _Row({required this.leading, required this.title, required this.onTap});
  final Widget leading;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return StatCard(
      onTap: onTap,
      child: Row(
        spacing: 14,
        children: [
          leading,
          Expanded(
            child: Text(title, style: t.text.labelL.copyWith(color: c.ink)),
          ),
          Icon(Icons.chevron_right_rounded, color: c.muted),
        ],
      ),
    );
  }
}
