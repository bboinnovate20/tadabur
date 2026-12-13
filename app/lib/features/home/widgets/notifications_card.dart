import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/screen_tint.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../goals/notifications.dart';
import '../../goals/reminders.dart' show remindersProvider;
import '../../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import '../home_state.dart' show clockProvider, dayKey, dayOf;
import 'prayer_card.dart' show prayerName;

/// On Home while reminders are set but the phone blocks notifications:
/// "Turn on notifications · after Fajr · Maghrib". Closed, it comes back
/// a week later (never a nag).
class NotificationsCard extends ConsumerStatefulWidget {
  const NotificationsCard({super.key});

  static const hiddenKey = 'home.notificationsCard.hidden';
  static const _hideFor = Duration(days: 7);

  @override
  ConsumerState<NotificationsCard> createState() => _NotificationsCardState();
}

class _NotificationsCardState extends ConsumerState<NotificationsCard> {
  var _closed = false;

  @override
  Widget build(BuildContext context) {
    if (_closed) return const SizedBox.shrink();
    final reminders = ref.watch(remindersProvider).value ?? const {};
    final any = reminders.values.any((l) => l.isNotEmpty);
    if (!any || ref.watch(notificationsEnabledProvider).value != false) {
      return const SizedBox.shrink();
    }
    final prefs = ref.watch(sharedPreferencesProvider);
    final now = ref.watch(clockProvider)();
    final hidden = prefs.getString(NotificationsCard.hiddenKey);
    if (hidden != null &&
        dayOf(now).difference(DateTime.parse(hidden)) <
            NotificationsCard._hideFor) {
      return const SizedBox.shrink();
    }
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final prayers = prayerReminders(reminders);
    final sub = prayers.isEmpty
        ? l.notifCardTimes
        : l.notifCardPrayers(
            [for (final p in prayers) prayerName(l, p)].join(' · '),
          );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
      decoration: ScreenTint.cardDecoration(context),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.goldsoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 20,
              color: c.goldink,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l.notifCardTitle,
                  style: t.text.labelL.copyWith(color: c.ink),
                ),
                Text(sub, style: t.text.caption.copyWith(color: c.muted)),
              ],
            ),
          ),
          FilledButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              ref.read(notificationsEnabledProvider.notifier).turnOn();
            },
            child: Text(l.notifCardTurnOn),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: Icon(Icons.close_rounded, size: 20, color: c.muted),
            onPressed: () {
              prefs.setString(NotificationsCard.hiddenKey, dayKey(dayOf(now)));
              setState(() => _closed = true);
            },
          ),
        ],
      ),
    );
  }
}
