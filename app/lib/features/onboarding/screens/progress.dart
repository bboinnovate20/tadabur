import '../onboarding_state.dart';

/// Fill of the top progress bar: name is the first step with a bar, intention the last.
double progressOf(OnboardingStep step) {
  const first = OnboardingStep.name, last = OnboardingStep.intention;
  return ((step.index - first.index + 1) / (last.index - first.index + 1))
      .clamp(0.0, 1.0);
}
