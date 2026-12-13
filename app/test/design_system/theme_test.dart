import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/app/app.dart';
import 'package:tadabr/app/theme_providers.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/design_system/tokens.g.dart';
import 'package:tadabr/design_system/tokens_ext.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('Tahajjud ${brightness.name} theme carries matching tokens', () {
      final theme = TadabrTheme.build(brightness);
      final t = theme.extension<TadabrTokens>()!;
      expect(theme.brightness, brightness);
      expect(t.brightness, brightness);
      expect(theme.scaffoldBackgroundColor, t.color.bg);
      expect(theme.colorScheme.primary, t.color.accent);
      expect(theme.textTheme.bodyLarge!.fontFamily, 'Figtree');
    });
  }

  test('lerp halfway mixes colours and keeps endpoints exact', () {
    final a = TadabrTokens.of(Brightness.light);
    final b = TadabrTokens.of(Brightness.dark);
    expect(a.lerp(b, 0).color.bg, a.color.bg);
    expect(a.lerp(b, 1).color.bg, b.color.bg);
    expect(a.lerp(b, 0.5).color.bg, Color.lerp(a.color.bg, b.color.bg, 0.5));
  });

  testWidgets('theme mode provider switches light and dark', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TadabrApp()),
    );
    await tester.pumpAndSettle();

    BuildContext ctx() => tester.element(find.byType(Scaffold));
    container.read(themeModeProvider.notifier).set(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(ctx().tokens.color.bg, tadabrLightColors.bg);

    container.read(themeModeProvider.notifier).set(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(ctx().tokens.color.bg, tadabrDarkColors.bg);
  });
}
