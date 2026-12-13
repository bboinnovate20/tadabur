import 'package:material_ui/material_ui.dart';

import 'tokens_ext.dart';

/// Builds Flutter's [ThemeData] from the Tadabr tokens so that stock widgets
/// (text, scaffold, dialogs) already look on-brand. Our own components read
/// `context.tokens` directly.
abstract final class TadabrTheme {
  /// Figma has no error colour yet; this is Material's default until one is designed.
  static const _error = Color(0xFFB3261E);
  static const _errorDark = Color(0xFFF2B8B5);

  static ThemeData build(
    Brightness brightness, {
    TadabrBrand brand = TadabrBrand.tahajjud,
  }) {
    final t = TadabrTokens.of(brightness, brand: brand);
    final c = t.color;
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onaccent,
      primaryContainer: c.accentsoft,
      onPrimaryContainer: c.ink,
      secondary: c.gold,
      onSecondary: c.goldink,
      secondaryContainer: c.goldsoft,
      onSecondaryContainer: c.goldink,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      outline: c.line,
      outlineVariant: c.line,
      error: dark ? _errorDark : _error,
      onError: dark ? const Color(0xFF601410) : const Color(0xFFFFFFFF),
    );
    TextStyle ink(TextStyle s) => s.copyWith(color: c.ink);
    final text = TextTheme(
      displayLarge: ink(t.text.displayXL),
      displayMedium: ink(t.text.displayL),
      displaySmall: ink(t.text.displayM),
      headlineMedium: ink(t.text.displayM),
      titleLarge: ink(t.text.labelL),
      titleMedium: ink(t.text.labelL),
      titleSmall: ink(t.text.labelM),
      bodyLarge: ink(t.text.bodyL),
      bodyMedium: ink(t.text.bodyM),
      bodySmall: t.text.caption.copyWith(color: c.muted),
      labelLarge: ink(t.text.labelL),
      labelMedium: ink(t.text.labelM),
      labelSmall: t.text.overline.copyWith(color: c.muted),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      dividerColor: c.line,
      fontFamily: t.text.bodyM.fontFamily,
      textTheme: text,
      // Material 3 Expressive where Flutter has it (icon and elevated buttons).
      iconButtonTheme: const IconButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      extensions: [t],
    );
  }
}
