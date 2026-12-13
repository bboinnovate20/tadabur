import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/segmented_control.dart';
import '../../components/tadabr_button.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../goals/goals.dart';
import '../goals/reminders.dart';
import '../home/home_state.dart';
import '../quran/quran_sheet.dart';
import 'cards.dart';

/// A card's routine: every day, or chosen days of the week. It shows in
/// Home's Today on its days only.

/// The short name of a weekday ([DateTime.monday] … [DateTime.sunday]).
String weekdayName(String locale, int weekday) =>
    DateFormat.E(locale).format(DateTime(2024, 1, weekday)); // 1 Jan 2024: Mon

/// "Daily", or the days: "Mon · Thu".
String routineLabel(AppLocalizations l, int weekdays) => weekdays == 0
    ? l.routineDaily
    : [
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          if (weekdays & weekdayBit(d) != 0) weekdayName(l.localeName, d),
      ].join(' · ');

/// Adds a card to the routine, or changes or removes its days.
Future<void> showRoutineSheet(BuildContext context, int card) =>
    showQuranSheet<void>(
      context: context,
      title: AppLocalizations.of(context).routineTitle,
      builder: (context) => _RoutineSheet(card: card),
    );

class _RoutineSheet extends ConsumerStatefulWidget {
  const _RoutineSheet({required this.card});
  final int card;

  @override
  ConsumerState<_RoutineSheet> createState() => _RoutineSheetState();
}

class _RoutineSheetState extends ConsumerState<_RoutineSheet> {
  late final UserGoal? _goal = ref
      .read(goalsProvider)
      .value?[cardGoalKey(widget.card)];
  late var _weekly = (_goal?.weekdays ?? 0) != 0;
  late var _days = _goal?.weekdays != null && _goal!.weekdays != 0
      ? _goal.weekdays
      : weekdayBit(ref.read(clockProvider)().weekday);

  Future<void> _save() async {
    unawaited(HapticFeedback.mediumImpact());
    final db = ref.read(userDbProvider);
    final days = _weekly ? _days : 0;
    _goal == null
        ? await addCardGoal(
            db,
            widget.card,
            ref.read(clockProvider)(),
            weekdays: days,
          )
        : await setCardDays(db, widget.card, days);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          SegmentedControl<bool>(
            segments: [
              (value: false, label: l.routineDaily),
              (value: true, label: l.routineWeekly),
            ],
            selected: _weekly,
            onChanged: (v) => setState(() => _weekly = v),
          ),
          if (_weekly)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                  FilterChip(
                    label: Text(weekdayName(l.localeName, d)),
                    selected: _days & weekdayBit(d) != 0,
                    showCheckmark: false,
                    backgroundColor: c.surface,
                    selectedColor: c.accentsoft,
                    side: BorderSide(
                      color: _days & weekdayBit(d) != 0 ? c.accent : c.line,
                    ),
                    labelStyle: t.text.labelM.copyWith(
                      color: _days & weekdayBit(d) != 0 ? c.accent : c.ink,
                    ),
                    onSelected: (on) {
                      final next = on
                          ? _days | weekdayBit(d)
                          : _days & ~weekdayBit(d);
                      if (next != 0) setState(() => _days = next);
                    },
                  ),
              ],
            ),
          TadabrButton(
            label: _goal == null ? l.routineAdd : l.routineSave,
            kind: TadabrButtonKind.gold,
            onPressed: _save,
          ),
          if (_goal != null)
            TadabrButton(
              label: l.routineRemove,
              kind: TadabrButtonKind.text,
              textColor: c.muted,
              onPressed: () async {
                final db = ref.read(userDbProvider);
                await removeGoal(db, cardGoalKey(widget.card));
                await clearGoalReminders(db, cardGoalKey(widget.card));
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
