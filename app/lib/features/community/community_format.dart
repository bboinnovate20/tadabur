import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// The calendar day in the person's timezone.
DateTime communityDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Still to come, and before next Monday.
bool communityInThisWeek(DateTime starts, DateTime now) {
  final today = communityDay(now);
  final day = communityDay(starts);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  final next = monday.add(const Duration(days: 7));
  return !day.isBefore(today) && day.isBefore(next);
}

String communityWeekday(BuildContext context, DateTime value) =>
    DateFormat('EEE', _locale(context)).format(communityDay(value));

String communityDayNumber(DateTime value) => '${communityDay(value).day}';

String communityMonth(BuildContext context, DateTime value) =>
    DateFormat('MMM', _locale(context)).format(communityDay(value));

String communityLongDate(BuildContext context, DateTime value) =>
    DateFormat('EEEE d MMMM', _locale(context)).format(communityDay(value));

String communityAgo(AppLocalizations l, DateTime created) {
  final days = communityDay(DateTime.now())
      .difference(communityDay(created))
      .inDays;
  if (days <= 0) return l.communityToday;
  if (days == 1) return l.communityYesterday;
  return l.communityDaysAgo(days);
}

String communityClock(BuildContext context, TimeOfDay time) {
  final value = DateTime(2026, 1, 1, time.hour, time.minute);
  final locale = _locale(context);
  if (MediaQuery.alwaysUse24HourFormatOf(context)) {
    return DateFormat('HH:mm', locale).format(value);
  }
  return DateFormat(
    'h:mm a',
    locale,
  ).format(value).replaceAll('AM', 'am').replaceAll('PM', 'pm');
}
