import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../components/screen_tint.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../onboarding/onboarding_state.dart';
import '../home_state.dart';

const _tabular = [FontFeature.tabularFigures()];

String prayerName(AppLocalizations l, Prayer p) => switch (p) {
  Prayer.fajr => l.onbPrayerFajr,
  Prayer.dhuhr => l.onbPrayerDhuhr,
  Prayer.asr => l.onbPrayerAsr,
  Prayer.maghrib => l.onbPrayerMaghrib,
  Prayer.isha => l.onbPrayerIsha,
};

/// A clock time in the person's 12- or 24-hour setting, without AM/PM.
String clockTime(BuildContext context, DateTime t) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat(
    MediaQuery.alwaysUse24HourFormatOf(context) ? 'HH:mm' : 'h:mm',
    locale,
  ).format(t);
}

/// The Home prayer card: the next prayer with a countdown and today's five
/// times. Without a location it offers to set one.
class PrayerCard extends ConsumerWidget {
  const PrayerCard({super.key, required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final where = ref.watch(prayerLocationProvider);
    final onHero = c.onhero;

    final Widget body;
    if (where == null) {
      // Wraps under the title when large text leaves no room beside it.
      body = Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: t.space.m,
        runSpacing: t.space.m,
        children: [
          Text(
            l.homePrayerTimes,
            style: t.text.displayM.copyWith(color: onHero),
          ),
          PressScale(
            child: Material(
              color: c.onhero,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(prayerLocationProvider.notifier).locate();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Text(
                    l.homeSetLocation,
                    style: t.text.labelM.copyWith(color: c.hero1),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      final day = PrayerDay.at(where, now);
      // Whole minutes left, rounded up, so it never reads "in 0m".
      final mins = (day.nextAt.difference(now).inSeconds / 60).ceil();
      final countdown = l.homeIn(
        mins >= 60
            ? l.homeHoursMinutes(mins ~/ 60, mins % 60)
            : l.homeMinutes(mins.clamp(1, 59)),
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: t.space.l,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              // "NEXT PRAYER" on the left, the calculation method top right.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Flexible(
                    child: Text(
                      [
                        l.homeNextPrayer,
                        ?ref.watch(prayerCityProvider),
                      ].join(' · ').toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.text.overline.copyWith(
                        color: onHero.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      l.homePrayerMethod,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: t.text.caption.copyWith(
                        color: onHero.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: t.space.m,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.homePrayerAt(
                            prayerName(l, day.next),
                            clockTime(context, day.nextAt),
                          ),
                          style: t.text.displayXL.copyWith(
                            color: onHero,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: ShapeDecoration(
                      color: c.gold,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      countdown,
                      // Dark ink on gold (about 10:1).
                      style: t.text.labelM.copyWith(
                        color: const Color(0xFF16123A),
                        fontFeatures: _tabular,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              for (final p in Prayer.values)
                Expanded(
                  child: _PrayerChip(
                    name: prayerName(l, p),
                    time: clockTime(context, day.times[p]!),
                    state: p == day.next && day.nextAt == day.times[p]
                        ? _ChipState.next
                        : day.passed(p, now)
                        ? _ChipState.passed
                        : _ChipState.upcoming,
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ScreenTint.edge(context)),
        gradient: LinearGradient(
          begin: const Alignment(-0.8, -1),
          end: const Alignment(0.8, 1),
          colors: [c.hero1, c.hero2],
        ),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: easeOutStrong,
        alignment: Alignment.topCenter,
        child: body,
      ),
    );
  }
}

enum _ChipState { passed, next, upcoming }

class _PrayerChip extends StatelessWidget {
  const _PrayerChip({
    required this.name,
    required this.time,
    required this.state,
  });

  final String name, time;
  final _ChipState state;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final onHero = c.onhero;
    final next = state == _ChipState.next;
    final upcoming = state == _ChipState.upcoming;
    return Container(
      padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
      decoration: BoxDecoration(
        color: next ? Colors.white.withValues(alpha: 0.12) : null,
        border: Border.all(
          color: next
              ? Colors.white.withValues(alpha: 0.28)
              : Colors.transparent,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        spacing: 6,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state == _ChipState.passed ? c.gold : null,
              border: state == _ChipState.passed
                  ? null
                  : Border.all(
                      color: onHero.withValues(alpha: upcoming ? 0.4 : 1),
                      width: 1.5,
                    ),
            ),
            child: state == _ChipState.passed
                ? Icon(Icons.check_rounded, size: 14, color: c.hero1)
                : null,
          ),
          // Shrinks to fit rather than overflowing (narrow screens, big text).
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              maxLines: 1,
              style: t.text.labelM.copyWith(
                color: onHero.withValues(alpha: upcoming ? 0.7 : 1),
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              maxLines: 1,
              style: t.text.caption.copyWith(
                color: onHero.withValues(alpha: 0.6),
                fontFeatures: _tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
