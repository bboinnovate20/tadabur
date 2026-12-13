import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

import 'helpers/app_harness.dart';

void main() {
  testWidgets('a new install starts onboarding', (tester) async {
    await pumpApp(tester);
    expect(find.text("Bismillah, let's begin"), findsOneWidget);
  });

  testWidgets('after onboarding the app shows Home', (tester) async {
    await pumpApp(tester, answers: const OnboardingAnswers(completed: true));
    expect(find.text('Assalamu alaikum'), findsOneWidget);
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
  });
}
