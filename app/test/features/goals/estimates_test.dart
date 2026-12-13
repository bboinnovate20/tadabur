import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/features/goals/estimates.dart';
import 'package:tadabr/l10n/generated/app_localizations_en.dart';

void main() {
  final l = AppLocalizationsEn();

  test('pages a day become how long the whole Quran takes', () {
    expect(finishEstimate(l, 30), 'Finish in 21 days');
    expect(finishEstimate(l, 20), 'Finish in 1 month');
    expect(finishEstimate(l, 5), 'Finish in about 4 months');
    expect(finishEstimate(l, 1), 'Finish in about 2 years');
    expect(finishEstimate(l, 2 / 7), 'Finish in about 6 years');
  });

  test('minutes become pages a day', () {
    expect(minutesEstimate(l, 15), 'About 8 pages a day');
    expect(minutesEstimate(l, 1), 'About 1 page a day');
  });
}
