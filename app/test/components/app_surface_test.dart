import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

import '../helpers/app_harness.dart';

const _done = OnboardingAnswers(
  step: OnboardingStep.allSet,
  name: 'Aisha',
  goals: {Goal.readQuran},
  completed: true,
);

void main() {
  testWidgets('iOS: the tab bar is glass', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await pumpApp(tester, answers: _done);
      expect(find.byType(LiquidGlass), findsWidgets);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Android: no glass (Material surfaces)', (tester) async {
    await pumpApp(tester, answers: _done);
    expect(find.byType(LiquidGlass), findsNothing);
  });
}
