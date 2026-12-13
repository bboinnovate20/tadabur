import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../components/segmented_control.dart';
import '../../data/quran/quran_providers.dart' show mushafPageCount;
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart';
import '../share/share_cards.dart';
import 'profile_widgets.dart';
import 'stats.dart';

/// Progress, opened from Profile: the streak, a calendar of reading, pages
/// by day this week or this Hijri month, and totals. Nothing here is a score.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final s = ref.watch(streaksProvider);
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(
          l.profileProgress,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          t.space.gutter,
          8,
          t.space.gutter,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          StatCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                StatTitle(
                  l.progressStreak,
                  trailing: ShareChip(
                    label: l.readerShare,
                    onTap: () => _shareStreak(context, ref),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: BigNumber(
                        value: '${s.current}',
                        caption: l.profileStreakDays(s.current),
                      ),
                    ),
                    Text(
                      l.profileBestStreak(s.best),
                      style: t.text.labelM.copyWith(color: c.muted),
                    ),
                  ],
                ),
                if (s.total > 0)
                  Text(
                    l.homeStreakTotal(s.total),
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _Calendar(),
          const SizedBox(height: 16),
          const _Chart(),
          const SizedBox(height: 16),
          const _Totals(),
        ],
      ),
    );
  }
}

/// Weeks as columns (Monday at the top), each day shaded by pages read.
class _Calendar extends ConsumerWidget {
  const _Calendar();

  static const _weeks = 17;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final byDay = ref.watch(readingByDayProvider);
    final today = dayOf(ref.watch(clockProvider)());
    final thisMonday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final first = DateTime(
      thisMonday.year,
      thisMonday.month,
      thisMonday.day - 7 * (_weeks - 1),
    );
    Color shade(int pages) => switch (pages) {
      0 => c.line,
      1 => c.accent.withValues(alpha: 0.3),
      < 5 => c.accent.withValues(alpha: 0.55),
      < 20 => c.accent.withValues(alpha: 0.8),
      _ => c.accent,
    };
    final narrow = MaterialLocalizations.of(context).narrowWeekdays;
    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          StatTitle(l.progressCalendar),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 3.0, label = 16.0;
              final cell = ((box.maxWidth - label) / _weeks - gap).clamp(
                6.0,
                18.0,
              );
              final weeks = [
                for (var w = 0; w < _weeks; w++)
                  DateTime(first.year, first.month, first.day + 7 * w),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  // A month's name over the week it starts in.
                  Row(
                    children: [
                      const SizedBox(width: label),
                      for (final (i, w) in weeks.indexed)
                        SizedBox(
                          width: cell + gap,
                          child: i == 0 || w.month != weeks[i - 1].month
                              ? Text(
                                  DateFormat.MMM(locale).format(w),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: t.text.caption.copyWith(
                                    color: c.muted,
                                  ),
                                )
                              : null,
                        ),
                    ],
                  ),
                  for (var d = 0; d < 7; d++)
                    Row(
                      children: [
                        SizedBox(
                          width: label,
                          child: d.isEven
                              ? Text(
                                  narrow[(d + 1) % 7],
                                  style: t.text.caption.copyWith(
                                    color: c.muted,
                                    fontSize: 10,
                                  ),
                                )
                              : null,
                        ),
                        for (final w in weeks)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: gap,
                              bottom: gap,
                            ),
                            child: Builder(
                              builder: (context) {
                                final day = DateTime(
                                  w.year,
                                  w.month,
                                  w.day + d,
                                );
                                final future = day.isAfter(today);
                                final pages = byDay[dayKey(day)]?.pages ?? 0;
                                return Container(
                                  width: cell,
                                  height: cell,
                                  decoration: BoxDecoration(
                                    color: future
                                        ? Colors.transparent
                                        : shade(pages),
                                    borderRadius: BorderRadius.circular(3),
                                    border: day == today
                                        ? Border.all(color: c.ink, width: 1.2)
                                        : null,
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 4,
            children: [
              Text(
                l.progressLess,
                style: t.text.caption.copyWith(color: c.muted),
              ),
              for (final n in [0, 1, 3, 10, 20])
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: shade(n),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              Text(
                l.progressMore,
                style: t.text.caption.copyWith(color: c.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _Span { week, month }

/// Pages read on each day of this week, or of this Hijri month.
class _Chart extends ConsumerStatefulWidget {
  const _Chart();

  @override
  ConsumerState<_Chart> createState() => _ChartState();
}

class _ChartState extends ConsumerState<_Chart> {
  var span = _Span.week;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final byDay = ref.watch(readingByDayProvider);
    final today = dayOf(ref.watch(clockProvider)());
    final narrow = MaterialLocalizations.of(context).narrowWeekdays;
    final List<DateTime> days;
    final String heading;
    if (span == _Span.week) {
      final monday = DateTime(
        today.year,
        today.month,
        today.day - today.weekday + 1,
      );
      days = [
        for (var i = 0; i < 7; i++)
          DateTime(monday.year, monday.month, monday.day + i),
      ];
      heading = l.progressWeek;
    } else {
      final h = HijriCalendar.fromDate(today);
      final start = DateTime(today.year, today.month, today.day - h.hDay + 1);
      days = [
        for (var i = 0; i < h.lengthOfMonth; i++)
          DateTime(start.year, start.month, start.day + i),
      ];
      heading = '${l.hijriMonth('m${h.hMonth}')} ${h.hYear}';
    }
    final values = [
      for (final d in days) d.isAfter(today) ? 0 : byDay[dayKey(d)]?.pages ?? 0,
    ];
    final total = values.fold(0, (a, b) => a + b);
    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          SegmentedControl<_Span>(
            compact: true,
            segments: [
              (value: _Span.week, label: l.progressWeek),
              (value: _Span.month, label: l.progressMonth),
            ],
            selected: span,
            onChanged: (s) => setState(() => span = s),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BigNumber(
                  value: l.progressPagesCount(total),
                  caption: heading,
                ),
              ),
              ShareChip(
                label: l.readerShare,
                onTap: () => showShareCard(
                  context,
                  card: (name) => MonthShareCard(
                    month: span == _Span.week ? l.shareThisWeek : heading,
                    week: span == _Span.week,
                    perDay: values,
                    name: name,
                  ),
                ),
              ),
            ],
          ),
          DayBars(
            key: ValueKey(span),
            highlightLast: false,
            values: values,
            labels: [
              for (final (i, d) in days.indexed)
                span == _Span.week
                    ? narrow[d.weekday % 7]
                    // The month: every fifth day numbered.
                    : (i + 1) % 5 == 0 || i == 0
                    ? '${i + 1}'
                    : '',
            ],
          ),
        ],
      ),
    );
  }
}

/// All time: pages, time, hadith and how much of the mushaf has been read.
enum _Range { month, all }

/// Totals for this Hijri month or all time, shareable as a list.
class _Totals extends ConsumerStatefulWidget {
  const _Totals();

  @override
  ConsumerState<_Totals> createState() => _TotalsState();
}

class _TotalsState extends ConsumerState<_Totals> {
  var range = _Range.all;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final today = dayOf(ref.watch(clockProvider)());
    final h = HijriCalendar.fromDate(today);
    final start = DateTime(today.year, today.month, today.day - h.hDay + 1);
    final end = DateTime(
      start.year,
      start.month,
      start.day + h.lengthOfMonth - 1,
    );
    final s = range == _Range.all
        ? ref.watch(totalsProvider)
        : ref.watch(periodTotalsProvider((dayKey(start), dayKey(end))));
    final hours = s.minutes ~/ 60;
    final time = hours > 0
        ? l.progressHours(hours, s.minutes % 60)
        : l.progressMinutes(s.minutes);
    final mushaf = l.progressMushafValue(s.mushafPages, mushafPageCount);
    Widget tile(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.accentsoft.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(t.radius.card - 6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(value, style: t.text.displayM.copyWith(color: c.ink)),
            Text(label, style: t.text.caption.copyWith(color: c.muted)),
          ],
        ),
      ),
    );
    void share() {
      final String title;
      final List<String> when;
      if (range == _Range.month) {
        title = l.shareThisMonth;
        when = [_hijriMonth(l, today), _gregorianSpan(context, start, end)];
      } else {
        final days = ref.read(readingByDayProvider).keys;
        if (days.isEmpty) {
          title = l.progressTotals;
          when = const [];
        } else {
          final first = DateTime.parse(
            days.reduce((a, b) => a.compareTo(b) <= 0 ? a : b),
          );
          title = l.shareAllTimeSince;
          when = [_hijriMonth(l, first), _gregorianSpan(context, first, first)];
        }
      }
      showShareCard(
        context,
        card: (name) => TotalsShareCard(
          title: title,
          when: when,
          stats: [
            ('${s.pages}', l.progressPagesRead),
            (time, l.progressTime),
            (mushaf, l.progressMushaf),
          ],
          name: name,
        ),
      );
    }

    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          StatTitle(
            range == _Range.all ? l.progressTotals : l.shareThisMonth,
            trailing: ShareChip(label: l.readerShare, onTap: share),
          ),
          SegmentedControl<_Range>(
            compact: true,
            segments: [
              (value: _Range.month, label: l.shareThisMonth),
              (value: _Range.all, label: l.progressTotals),
            ],
            selected: range,
            onChanged: (r) => setState(() => range = r),
          ),
          Row(
            spacing: 10,
            children: [
              tile(l.progressPagesRead, '${s.pages}'),
              tile(l.progressTime, time),
            ],
          ),
          Row(
            spacing: 10,
            children: [
              tile(l.progressHadith, '${s.hadith}'),
              tile(l.progressMushaf, mushaf),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Jumada al-Akhirah 1448": the Hijri month [day] falls in.
String _hijriMonth(AppLocalizations l, DateTime day) {
  final h = HijriCalendar.fromDate(day);
  return '${l.hijriMonth('m${h.hMonth}')} ${h.hYear}';
}

/// The Gregorian month(s) from [from] to [to]: "December 2026", or
/// "November – December 2026" when a Hijri month spans two.
String _gregorianSpan(BuildContext context, DateTime from, DateTime to) {
  final locale = Localizations.localeOf(context).toString();
  final full = DateFormat.yMMMM(locale);
  if (from.year == to.year && from.month == to.month) return full.format(from);
  final first = from.year == to.year
      ? DateFormat.MMMM(locale).format(from)
      : full.format(from);
  return '$first – ${full.format(to)}';
}

/// The streak as a share card: this week's days, Monday first.
void _shareStreak(BuildContext context, WidgetRef ref) {
  final s = ref.read(streaksProvider);
  final active = ref.read(activeDaysProvider);
  final today = dayOf(ref.read(clockProvider)());
  final monday = DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1,
  );
  final days = [
    for (var i = 0; i < 7; i++)
      DateTime(monday.year, monday.month, monday.day + i),
  ];
  final narrow = MaterialLocalizations.of(context).narrowWeekdays;
  showShareCard(
    context,
    card: (name) => StreakShareCard(
      days: s.current,
      best: s.best,
      week: [
        for (final d in days)
          d.isAfter(today) ? null : active.contains(dayKey(d)),
      ],
      weekLabels: [for (final d in days) narrow[d.weekday % 7]],
      name: name,
    ),
  );
}
