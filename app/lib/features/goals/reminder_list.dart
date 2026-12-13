import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/screen_tint.dart';
import '../../components/segmented_control.dart';
import '../../components/tadabr_button.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/widgets/prayer_card.dart' show prayerName;
import '../onboarding/onboarding_state.dart';
import '../quran/quran_sheet.dart';
import 'notifications.dart';
import 'reminders.dart';

String _clock(BuildContext context, int minuteOfDay) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// A reminder in words: "After Fajr", "5:00 PM".
String reminderText(BuildContext context, GoalReminder r) {
  final t = timeOf(r);
  return reminderLabel(
    AppLocalizations.of(context),
    t,
    t.minuteOfDay == null ? '' : _clock(context, t.minuteOfDay!),
  );
}

/// The reminder times of [goal] ('' = the general times), each removable,
/// and "Add time".
class ReminderList extends ConsumerWidget {
  const ReminderList({super.key, required this.goal});
  final String goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final list = ref.watch(remindersProvider).value?[goal] ?? const [];
    final db = ref.read(userDbProvider);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: ScreenTint.cardDecoration(context),
        child: Column(
          children: [
            for (final r in list)
              ListTile(
                leading: Icon(
                  Icons.notifications_none_rounded,
                  color: c.accent,
                ),
                title: Text(
                  reminderText(context, r),
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                trailing: IconButton(
                  tooltip: l.reminderRemove,
                  icon: AppIcon.bin(color: c.muted),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    removeReminder(db, r.id);
                  },
                ),
              ),
            ListTile(
              leading: Icon(Icons.add_rounded, color: c.accent),
              title: Text(
                l.reminderAdd,
                style: t.text.labelL.copyWith(color: c.accent),
              ),
              onTap: () async {
                final time = await pickReminderTime(context);
                if (time == null) return;
                await addReminder(db, goal, time);
                // A reminder needs notifications: ask, once it is chosen.
                if (ref.read(notificationsEnabledProvider).value == false) {
                  await ref.read(reminderNotificationsProvider).request();
                  await ref
                      .read(notificationsEnabledProvider.notifier)
                      .refresh();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a reminder time: around a prayer (before or after, minutes) or a
/// time of day.
Future<ReminderTime?> pickReminderTime(BuildContext context) =>
    showQuranSheet<ReminderTime>(
      context: context,
      title: AppLocalizations.of(context).reminderAdd,
      builder: (context) => const _ReminderPicker(),
    );

class _ReminderPicker extends StatefulWidget {
  const _ReminderPicker();

  @override
  State<_ReminderPicker> createState() => _ReminderPickerState();
}

class _ReminderPickerState extends State<_ReminderPicker> {
  var _aroundPrayer = true;
  var _after = true;
  var _prayer = Prayer.fajr;
  var _minutes = 0;
  var _time = const TimeOfDay(hour: 17, minute: 0);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    Widget chip(String label, bool on, VoidCallback onTap) => ChoiceChip(
      label: Text(label),
      selected: on,
      showCheckmark: false,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        onTap();
      },
    );
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      children: [
        SegmentedControl<bool>(
          segments: [
            (value: true, label: l.reminderAroundPrayer),
            (value: false, label: l.reminderAtTime),
          ],
          selected: _aroundPrayer,
          onChanged: (v) => setState(() => _aroundPrayer = v),
        ),
        const SizedBox(height: 16),
        if (_aroundPrayer) ...[
          Wrap(
            spacing: 8,
            children: [
              chip(
                l.reminderBefore,
                !_after,
                () => setState(() => _after = false),
              ),
              chip(
                l.reminderAfterLabel,
                _after,
                () => setState(() => _after = true),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in Prayer.values)
                chip(
                  prayerName(l, p),
                  _prayer == p,
                  () => setState(() => _prayer = p),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  _minutes == 0
                      ? (_after
                            ? l.reminderAfter(prayerName(l, _prayer))
                            : l.reminderMinBefore(5, prayerName(l, _prayer)))
                      : _after
                      ? l.reminderMinAfter(_minutes, prayerName(l, _prayer))
                      : l.reminderMinBefore(_minutes, prayerName(l, _prayer)),
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
              ),
              IconButton(
                tooltip: '−',
                onPressed: _minutes == 0
                    ? null
                    : () => setState(() => _minutes -= 5),
                icon: const Icon(Icons.remove_rounded),
              ),
              IconButton(
                tooltip: '+',
                onPressed: _minutes >= 120
                    ? null
                    : () => setState(() => _minutes += 5),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ] else
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l.reminderAtTime,
              style: t.text.labelL.copyWith(color: c.ink),
            ),
            trailing: Text(
              _clock(context, _time.hour * 60 + _time.minute),
              style: t.text.labelL.copyWith(color: c.accent),
            ),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _time,
              );
              if (picked != null) setState(() => _time = picked);
            },
          ),
        const SizedBox(height: 20),
        TadabrButton(
          label: l.reminderSave,
          onPressed: () {
            unawaited(HapticFeedback.mediumImpact());
            Navigator.of(context).pop<ReminderTime>(
              _aroundPrayer
                  ? (
                      prayer: _prayer,
                      // "Before" with no minutes means 5 minutes before.
                      offset: _after
                          ? _minutes
                          : -(_minutes == 0 ? 5 : _minutes),
                      minuteOfDay: null,
                    )
                  : (
                      prayer: null,
                      offset: 0,
                      minuteOfDay: _time.hour * 60 + _time.minute,
                    ),
            );
          },
        ),
      ],
    );
  }
}
