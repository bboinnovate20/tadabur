import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../onboarding/onboarding_state.dart' show Prayer;
import '../../quran/widgets/quran_widgets.dart' show tabular;
import '../home_state.dart';
import 'prayer_card.dart' show clockTime;

/// Where the year is: Ramadan itself, or the two months before it (Rajab
/// and Shaban), when Home counts the days. Umm al-Qura dates, so the start
/// is "expected": the moon sighting may move it a day.
typedef RamadanSeason = ({
  bool during,
  int year,

  /// Day of Ramadan (during), else 0.
  int day,

  /// Days in this Ramadan (29 or 30).
  int length,

  /// 1 Ramadan, as a Gregorian day.
  DateTime start,

  /// Whole days from today to [start] (before), else 0.
  int daysLeft,
});

RamadanSeason? ramadanSeason(DateTime now) {
  final today = dayOf(now);
  final h = HijriCalendar.fromDate(today);
  if (h.hMonth < 7 || h.hMonth > 9) return null;
  final cal = HijriCalendar();
  final start = cal.hijriToGregorian(h.hYear, 9, 1);
  final length = cal.getDaysInMonth(h.hYear, 9);
  final during = h.hMonth == 9;
  return (
    during: during,
    year: h.hYear,
    day: during ? h.hDay : 0,
    length: length,
    start: start,
    daysLeft: during ? 0 : dayOf(start).difference(today).inDays,
  );
}

// The night sky of the share card (Share background/Night sky).
const _night1 = Color(0xFF1A2556);
const _night2 = Color(0xFF0F0D1F);

/// Home's Ramadan card: the days until it in Rajab and Shaban, then the
/// day of Ramadan with suhoor and iftar. Hidden the rest of the year.
class RamadanCard extends ConsumerWidget {
  const RamadanCard({super.key, required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final season = ramadanSeason(now);
    if (season == null) return const SizedBox.shrink();
    final t = context.tokens;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.radius.card),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_night1, _night2],
        ),
      ),
      child: Stack(
        children: [
          // The crescent rests in the corner, partly off the card.
          PositionedDirectional(
            end: -2,
            top: -4,
            child: ExcludeSemantics(
              child: SvgPicture.asset(
                'assets/ramadan/crescent.svg',
                height: 132,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: season.during
                ? _During(season: season, now: now)
                : _Before(season: season),
          ),
        ],
      ),
    );
  }

  static TextStyle overline(BuildContext context) => context
      .tokens
      .text
      .overline
      .copyWith(color: context.tokens.color.goldhi.withValues(alpha: 0.85));
}

/// "59 days until Ramadan · Expected Monday 8 February".
class _Before extends StatelessWidget {
  const _Before({required this.season});
  final RamadanSeason season;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final onHero = c.onhero;
    final tonight = season.daysLeft <= 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          l.ramadanTitle(season.year).toUpperCase(),
          style: RamadanCard.overline(context),
        ),
        if (tonight)
          Text(l.ramadanTonight, style: t.text.displayM.copyWith(color: onHero))
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 12,
            children: [
              // The number on its own tile, like a page of a calendar.
              Container(
                constraints: const BoxConstraints(minWidth: 64),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: onHero.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.gold.withValues(alpha: 0.35)),
                ),
                child: Text(
                  '${season.daysLeft}',
                  textAlign: TextAlign.center,
                  style: t.text.displayL.copyWith(
                    color: c.goldhi,
                    fontFeatures: tabular,
                    height: 1.1,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  l.ramadanDaysUntil(season.daysLeft),
                  style: t.text.labelL.copyWith(color: onHero),
                ),
              ),
            ],
          ),
        Text(
          l.ramadanExpected(
            DateFormat('EEEE d MMMM', locale).format(season.start),
          ),
          style: t.text.caption.copyWith(color: onHero.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}

/// "Day 12 of 29", suhoor and iftar, and the month as a row of days.
class _During extends ConsumerWidget {
  const _During({required this.season, required this.now});
  final RamadanSeason season;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final onHero = c.onhero;
    final where = ref.watch(prayerLocationProvider);
    final times = where == null ? null : PrayerDay.at(where, now).times;
    final suhoor = times?[Prayer.fajr];
    final iftar = times?[Prayer.maghrib];

    String inTime(DateTime at) {
      final mins = (at.difference(now).inSeconds / 60).ceil();
      return l.homeIn(
        mins >= 60
            ? l.homeHoursMinutes(mins ~/ 60, mins % 60)
            : l.homeMinutes(mins.clamp(1, 59)),
      );
    }

    // The next of the two, if it is still to come today.
    final next = suhoor != null && now.isBefore(suhoor)
        ? suhoor
        : iftar != null && now.isBefore(iftar)
        ? iftar
        : null;

    Widget time(String label, DateTime at) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            label,
            style: t.text.caption.copyWith(
              color: onHero.withValues(alpha: 0.7),
            ),
          ),
          Text(
            clockTime(context, at),
            style: t.text.displayM.copyWith(
              color: at == next ? c.goldhi : onHero,
              fontFeatures: tabular,
            ),
          ),
          if (at == next)
            Text(inTime(at), style: t.text.caption.copyWith(color: c.goldhi)),
        ],
      ),
    );

    final lastTen = season.day > season.length - 10;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              l.ramadanTitle(season.year).toUpperCase(),
              style: RamadanCard.overline(context),
            ),
            Text(
              l.ramadanDay(season.day, season.length),
              style: t.text.displayM.copyWith(color: onHero),
            ),
            if (lastTen)
              Text(
                l.ramadanLastTen,
                style: t.text.caption.copyWith(color: c.goldhi),
              ),
          ],
        ),
        if (suhoor != null && iftar != null)
          Padding(
            // Clear of the crescent.
            padding: const EdgeInsetsDirectional.only(end: 40),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                time(l.ramadanSuhoorEnds, suhoor),
                time(l.ramadanIftar, iftar),
              ],
            ),
          ),
        _Days(season: season),
      ],
    );
  }
}

/// One mark per day: passed, today, to come; the last ten in gold.
class _Days extends StatelessWidget {
  const _Days({required this.season});
  final RamadanSeason season;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.color;
    return Semantics(
      label: AppLocalizations.of(context).ramadanDay(season.day, season.length),
      excludeSemantics: true,
      child: Row(
        spacing: 3,
        children: [
          for (var d = 1; d <= season.length; d++)
            Expanded(
              child: Container(
                height: d == season.day ? 8 : 5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: d <= season.day
                      ? (d > season.length - 10 ? c.gold : c.goldhi)
                      : d > season.length - 10
                      ? c.gold.withValues(alpha: 0.3)
                      : c.onhero.withValues(alpha: 0.16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
