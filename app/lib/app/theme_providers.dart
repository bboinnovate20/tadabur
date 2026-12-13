import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens_ext.dart';
import '../features/onboarding/onboarding_state.dart'
    show sharedPreferencesProvider;

/// The app's look, picked from Home: Light (the default, decided 11 Dec
/// 2026), Tahajjud by night, or Fajr Clay. Saved on the phone.
enum AppTheme {
  light(TadabrBrand.tahajjud, Brightness.light),
  tahajjud(TadabrBrand.tahajjud, Brightness.dark),
  fajrClay(TadabrBrand.fajrClay, Brightness.light);

  const AppTheme(this.brand, this.brightness);
  final TadabrBrand brand;
  final Brightness brightness;
}

final appThemeProvider = NotifierProvider<AppThemeNotifier, AppTheme>(
  AppThemeNotifier.new,
);

class AppThemeNotifier extends Notifier<AppTheme> {
  static const storageKey = 'app.theme';

  @override
  AppTheme build() =>
      AppTheme.values.asNameMap()[ref
          .read(sharedPreferencesProvider)
          .getString(storageKey)] ??
      AppTheme.light;

  void set(AppTheme theme) {
    ref.read(sharedPreferencesProvider).setString(storageKey, theme.name);
    state = theme;
  }
}

/// Light or dark, from the theme picked. The debug design system screen can
/// still force a mode.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(appThemeProvider).brightness == Brightness.dark
      ? ThemeMode.dark
      : ThemeMode.light;

  void set(ThemeMode mode) => state = mode;
}
