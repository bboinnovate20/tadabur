import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart' show clockProvider;
import '../home/widgets/prayer_card.dart' show clockTime;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import '../quran/quran_sheet.dart';
import 'notifications.dart';
import 'reminders.dart' show remindersProvider;

/// Under the reminder times: a notification at each prayer, and reminders
/// over the lock screen (Android).
class ReminderOptionsCard extends ConsumerWidget {
  const ReminderOptionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final o = ref.watch(reminderOptionsProvider);
    final set = ref.read(reminderOptionsProvider.notifier);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: ScreenTint.cardDecoration(context),
        child: Column(
          children: [
            SwitchListTile(
              secondary: Icon(Icons.mosque_outlined, color: c.accent),
              title: Text(
                l.reminderPrayers,
                style: t.text.labelL.copyWith(color: c.ink),
              ),
              value: o.prayers,
              onChanged: (on) => _change(ref, () => set.setPrayers(on)),
            ),
            if (o.fullScreenAllowed != null)
              SwitchListTile(
                secondary: Icon(Icons.smartphone_rounded, color: c.accent),
                title: Text(
                  l.reminderFullScreen,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                subtitle: Text(
                  l.reminderFullScreenSub,
                  style: t.text.caption.copyWith(color: c.muted),
                ),
                value: o.fullScreen && o.fullScreenAllowed!,
                onChanged: (on) => _change(ref, () => set.setFullScreen(on)),
              ),
            // Android 14: prayer times would otherwise be some minutes late.
            if (o.prayers && !o.exact)
              ListTile(
                leading: Icon(Icons.alarm_rounded, color: c.accent),
                title: Text(
                  l.reminderExact,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                trailing: TextButton(
                  onPressed: set.allowExact,
                  child: Text(l.reminderAllow),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Any of these needs notifications: asked for once one is turned on.
  Future<void> _change(WidgetRef ref, Future<void> Function() change) async {
    await HapticFeedback.selectionClick();
    await change();
    if (ref.read(notificationsEnabledProvider).value == false) {
      await ref.read(reminderNotificationsProvider).request();
      await ref.read(notificationsEnabledProvider.notifier).refresh();
    }
  }
}

const _askedKey = 'reminders.fullScreen.asked';

/// Once, after notifications are on: whether reminders may cover the lock
/// screen. Returns false when it wasn't shown.
Future<bool> offerFullScreenOnce(BuildContext context, WidgetRef ref) async {
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(_askedKey) ?? false) return false;
  if (ref.read(notificationsEnabledProvider).value != true) return false;
  final o = ref.read(reminderOptionsProvider);
  final reminds =
      o.prayers ||
      (ref.read(remindersProvider).value ?? const {}).values.any(
        (r) => r.isNotEmpty,
      );
  if (o.fullScreenAllowed == null || o.fullScreen || !reminds) return false;
  await prefs.setBool(_askedKey, true);
  if (!context.mounted) return false;
  final on = await showQuranSheet<bool>(
    context: context,
    title: AppLocalizations.of(context).reminderAskTitle,
    builder: (_) => const FullScreenAsk(),
  );
  if (on ?? false) {
    await ref.read(reminderOptionsProvider.notifier).setFullScreen(true);
  }
  return true;
}

/// What a full-screen reminder looks like, with prayer times beside it.
class FullScreenAsk extends ConsumerWidget {
  const FullScreenAsk({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final o = ref.watch(reminderOptionsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Center(child: _Preview(time: ref.watch(clockProvider)())),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l.reminderPrayers,
              style: t.text.labelL.copyWith(color: c.ink),
            ),
            value: o.prayers,
            onChanged: (on) =>
                ref.read(reminderOptionsProvider.notifier).setPrayers(on),
          ),
          TadabrButton(
            label: l.reminderAskTurnOn,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.reminderNotNow),
          ),
        ],
      ),
    );
  }
}

/// A small phone with the reminder on it.
class _Preview extends StatelessWidget {
  const _Preview({required this.time});
  final DateTime time;

  static const _cream = Color(0xFFF3ECDB);
  static const _gold = Color(0xFFE9CE92);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    Widget bar(double width, double height, Color colour) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: 156,
        height: 264,
        padding: const EdgeInsets.fromLTRB(12, 22, 12, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: t.color.ink, width: 3),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B318F), Color(0xFF1B1547)],
          ),
        ),
        child: Column(
          children: [
            Text(
              clockTime(context, time),
              textScaler: TextScaler.noScaling,
              style: t.text.displayM.copyWith(color: _cream, fontSize: 30),
            ),
            const SizedBox(height: 4),
            Text(
              l.reminderRoutineReady,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: t.text.displayM.copyWith(
                color: _gold,
                fontSize: 14,
                height: 1.2,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  for (final w in const [70.0, 48.0, 60.0])
                    Row(
                      spacing: 6,
                      children: [bar(5, 5, _gold), bar(w, 5, _cream)],
                    ),
                ],
              ),
            ),
            const Spacer(),
            bar(130, 22, _gold),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                bar(61, 18, Colors.white12),
                bar(61, 18, Colors.white12),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
