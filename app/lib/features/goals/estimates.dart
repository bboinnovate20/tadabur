import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart' show mushafPages;

/// Roughly how long one mushaf page takes to read aloud, for estimates only.
const minutesPerPage = 2;

/// How long the whole Quran takes at [pagesPerDay]: "Finish in 30 days",
/// "Finish in 1 month", "Finish in about 4 months", "Finish in about 2 years".
String finishEstimate(AppLocalizations l, double pagesPerDay) {
  if (pagesPerDay <= 0) return '';
  final days = (mushafPages / pagesPerDay).ceil();
  if (days < 28) return l.estimateDays(days);
  if (days < 365) {
    final months = (days / 30).round();
    return months == 1 && days <= 31
        ? l.estimateOneMonth
        : l.estimateMonths(months);
  }
  return l.estimateYears((days / 365).round());
}

/// What [minutes] a day comes to in pages: "About 8 pages a day".
String minutesEstimate(AppLocalizations l, int minutes) =>
    l.estimatePagesADay((minutes / minutesPerPage).round().clamp(1, 999));
