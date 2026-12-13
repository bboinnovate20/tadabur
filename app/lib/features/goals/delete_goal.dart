import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/tadabr_button.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart' show activityProvider;
import '../onboarding/onboarding_state.dart';
import 'goals.dart';
import 'reminders.dart';

/// Asks before a goal is deleted with everything recorded for it. True when
/// confirmed.
Future<bool> confirmDeleteGoal(BuildContext context, String name) async =>
    await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.tokens.color.bg,
      builder: (context) => _DeleteSheet(name: name),
    ) ??
    false;

class _DeleteSheet extends StatelessWidget {
  const _DeleteSheet({required this.name});
  final String name;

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
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink),
                child: AppIcon.bin(color: c.bg, size: 30),
              ),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: IconButton(
                  tooltip: l.goalDeleteCancel,
                  onPressed: () => Navigator.of(context).pop(false),
                  style: IconButton.styleFrom(backgroundColor: c.surface),
                  icon: Icon(Icons.close_rounded, color: c.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l.goalDeleteTitle(name),
            textAlign: TextAlign.center,
            style: t.text.displayM.copyWith(color: c.ink),
          ),
          const SizedBox(height: 10),
          Text(
            l.goalDeleteBody,
            textAlign: TextAlign.center,
            style: t.text.bodyL.copyWith(color: c.muted),
          ),
          const SizedBox(height: 28),
          TadabrButton(
            label: l.goalDeleteConfirm,
            kind: TadabrButtonKind.danger,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          TadabrButton(
            label: l.goalDeleteCancel,
            kind: TadabrButtonKind.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}

/// Deletes the goal [kind] (a saved goal: Quran, hadith or a dua card's
/// routine) with its reminders, its ticks and the reading logged for it.
/// [goal], for Home's routines, also forgets the days it was marked done.
/// Badges are kept.
Future<void> deleteGoalData(WidgetRef ref, {String? kind, Goal? goal}) async {
  final db = ref.read(userDbProvider);
  if (kind != null) {
    await removeGoal(db, kind);
    await clearGoalReminders(db, kind);
    await (db.delete(db.goalTicks)..where((t) => t.goal.equals(kind))).go();
    await (db.delete(db.readingLog)..where((r) => r.goal.equals(kind))).go();
  } else if (goal != null &&
      ref.read(onboardingProvider).goals.contains(goal)) {
    ref.read(onboardingProvider.notifier).toggleGoal(goal);
  }
  if (goal != null) ref.read(activityProvider.notifier).forget(goal);
}
