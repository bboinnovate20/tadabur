import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/tadabr_button.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_sheet.dart' show SyncNudge, offerSyncOnce;
import '../badges/badges.dart' show BadgeId;
import '../goals/goals.dart' show goalsProvider, quranGoalKey;
import '../goals/manage_goals_screen.dart' show goalName;
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import '../onboarding/onboarding_state.dart' show Goal;
import 'athar.dart';

// Athar's warm night stage (Atoms' Hall of Fame, in Tadabr's gold).
const _stageTop = Color(0xFF3A3224);
const _stageBottom = Color(0xFF1E1B26);
const _gold1 = Color(0xFFFFD58A);
const _gold2 = Color(0xFFF4A93B);
const _onGold = Color(0xFF2A2116);
const _onStage = Color(0xFFF7F1E6);
const _muted = Color(0xFFC9BFAE);

const _goldGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [_gold1, _gold2],
);

/// The star in a gold circle that marks Athar.
class AtharMark extends StatelessWidget {
  const AtharMark({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: _goldGradient,
    ),
    child: Icon(
      Icons.star_outline_rounded,
      color: Colors.white,
      size: size / 2,
    ),
  );
}

String _range(BuildContext context, String start, String end) {
  final f = DateFormat.yMMMd(Localizations.localeOf(context).toString());
  return '${f.format(DateTime.parse(start))} – ${f.format(DateTime.parse(end))}';
}

/// Asks before moving a habit to Athar.
Future<bool> confirmAddToAthar(BuildContext context, String name) async {
  final l = AppLocalizations.of(context);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.tokens.color.bg,
    builder: (context) {
      final t = context.tokens;
      final c = t.color;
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
          spacing: 12,
          children: [
            const Center(child: AtharMark()),
            const SizedBox(height: 8),
            Text(
              l.atharAddTitle(name),
              textAlign: TextAlign.center,
              style: t.text.displayM.copyWith(color: c.ink),
            ),
            Text(
              l.atharAddBody,
              textAlign: TextAlign.center,
              style: t.text.bodyL.copyWith(color: c.muted),
            ),
            const SizedBox(height: 16),
            TadabrButton(
              label: l.atharAdd,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            TadabrButton(
              label: l.goalDeleteCancel,
              kind: TadabrButtonKind.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      );
    },
  );
  return ok ?? false;
}

/// Confirms, moves [g] to Athar, shows the Kudos screen, then (signed out,
/// the first time) the sign-in reminder.
Future<void> addToAthar(BuildContext context, WidgetRef ref, Goal g) async {
  final l = AppLocalizations.of(context);
  final host = Navigator.of(context, rootNavigator: true).context;
  if (!await confirmAddToAthar(context, goalName(l, g))) return;
  final entry = await moveToAthar(ref, g);
  if (!host.mounted) return;
  await showAtharKudos(host, entry);
  if (host.mounted) await offerSyncOnce(host, ref, SyncNudge.athar);
}

/// Atoms' "Kudos": the habit's card with its record, then Visit Athar or
/// Back to goals.
Future<void> showAtharKudos(BuildContext context, AtharEntry entry) =>
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => _Kudos(entry: entry),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );

class _Kudos extends StatelessWidget {
  const _Kudos({required this.entry});
  final AtharEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.viewPaddingOf(context);
    return Scaffold(
      backgroundColor: _stageBottom,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_stageTop, _stageBottom],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, pad.top + 40, 24, pad.bottom + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AtharMark()),
              const SizedBox(height: 24),
              Text(
                l.atharAdded,
                textAlign: TextAlign.center,
                style: t.text.displayM.copyWith(color: _onStage),
              ),
              const Spacer(),
              _EntryCard(entry: entry),
              const Spacer(),
              TadabrButton(
                label: l.atharVisit,
                kind: TadabrButtonKind.onHero,
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  unawaited(router.push('/athar'));
                },
              ),
              const SizedBox(height: 12),
              TadabrButton(
                label: l.atharBackGoals,
                kind: TadabrButtonKind.text,
                textColor: _onStage,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The habit's name and dates on gold, its record below.
class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});
  final AtharEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    Widget stat(String label, String value) => Expanded(
      child: Column(
        spacing: 2,
        children: [
          Text(label, style: t.text.labelM.copyWith(color: _onStage)),
          Text(value, style: t.text.displayM.copyWith(color: _onStage)),
        ],
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _gold1, width: 1.5),
        color: const Color(0xFF4A3F2E),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(gradient: _goldGradient),
            child: Column(
              spacing: 6,
              children: [
                Text(
                  entry.khatm ? l.quranFinishedTitle : goalName(l, entry.goal),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'DM Serif Display',
                    fontSize: 28,
                    color: _onGold,
                  ),
                ),
                Text(
                  _range(context, entry.start, entry.end),
                  style: t.text.bodyM.copyWith(color: _onGold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                stat(l.atharTimes, '${entry.times}'),
                stat(l.atharBest, '${entry.best}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Athar: every habit moved there and every Quran finished, as gold
/// circles; tapping one shows its record.
class AtharScreen extends ConsumerWidget {
  const AtharScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final entries = ref.watch(atharProvider).reversed.toList();
    return Scaffold(
      backgroundColor: _stageBottom,
      appBar: AppBar(
        backgroundColor: _stageTop,
        foregroundColor: _onStage,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.atharTitle,
              style: t.text.displayM.copyWith(color: _onStage),
            ),
            Text(
              l.atharCount(entries.length),
              style: t.text.caption.copyWith(color: _muted),
            ),
          ],
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_stageTop, _stageBottom],
          ),
        ),
        child: entries.isEmpty
            ? Center(
                child: Text(
                  l.atharNone,
                  style: t.text.bodyL.copyWith(color: _muted),
                ),
              )
            : ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  48,
                  24,
                  48,
                  MediaQuery.viewPaddingOf(context).bottom + 24,
                ),
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, i) => _Circle(entry: entries[i]),
              ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.entry});
  final AtharEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final name = entry.khatm ? l.quranFinishedTitle : goalName(l, entry.goal);
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: _goldGradient),
          child: InkWell(
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(showAtharKudos(context, entry));
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                if (entry.khatm)
                  Image.asset(
                    BadgeId.khatm.image(earned: true),
                    width: 72,
                    height: 72,
                    excludeFromSemantics: true,
                  )
                else
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _onGold,
                    ),
                    child: Text(
                      '${entry.times}',
                      style: t.text.displayM.copyWith(color: _onStage),
                    ),
                  ),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'DM Serif Display',
                    fontSize: 22,
                    color: _onGold,
                  ),
                ),
                Text(
                  _range(context, entry.start, entry.end),
                  style: t.text.caption.copyWith(color: _onGold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The Quran goal read to the end: Start again, or Add to Athar.
Future<void> showQuranFinishedSheet(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final g = ref.read(goalsProvider).value?[quranGoalKey];
  if (g == null) return;
  final today = dayKey(dayOf(ref.read(clockProvider)()));
  final again = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.tokens.color.bg,
    builder: (context) {
      final t = context.tokens;
      final c = t.color;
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
          spacing: 12,
          children: [
            Center(
              child: Image.asset(
                BadgeId.khatm.image(earned: true),
                width: 96,
                height: 96,
                excludeFromSemantics: true,
              ),
            ),
            Text(
              l.quranFinishedTitle,
              textAlign: TextAlign.center,
              style: t.text.displayM.copyWith(color: c.ink),
            ),
            Text(
              _range(context, g.startDay, today),
              textAlign: TextAlign.center,
              style: t.text.bodyL.copyWith(color: c.muted),
            ),
            const SizedBox(height: 16),
            TadabrButton(
              label: l.quranFinishedAgain,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            TadabrButton(
              label: l.atharAdd,
              kind: TadabrButtonKind.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      );
    },
  );
  if (again == null) return;
  final entry = await finishQuran(ref, again: again);
  if (again || entry == null || !context.mounted) return;
  await showAtharKudos(context, entry);
  if (context.mounted) await offerSyncOnce(context, ref, SyncNudge.athar);
}
