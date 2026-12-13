import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// The Figma brands the app's colours come from.
enum TadabrBrand { tahajjud, fajrClay }

/// All Tadabr design tokens for one brightness, carried in the theme.
/// Widgets read them with `context.tokens` and never use raw colours or numbers.
@immutable
class TadabrTokens extends ThemeExtension<TadabrTokens> {
  const TadabrTokens({
    required this.brightness,
    this.brand = TadabrBrand.tahajjud,
    required this.color,
    required this.space,
    required this.radius,
    required this.text,
    required this.cardShadow,
  });

  factory TadabrTokens.of(
    Brightness brightness, {
    TadabrBrand brand = TadabrBrand.tahajjud,
  }) => TadabrTokens(
    brightness: brightness,
    brand: brand,
    color: switch ((brand, brightness)) {
      (TadabrBrand.tahajjud, Brightness.dark) => tadabrDarkColors,
      (TadabrBrand.tahajjud, Brightness.light) => tadabrLightColors,
      (TadabrBrand.fajrClay, Brightness.dark) => fajrClayDarkColors,
      (TadabrBrand.fajrClay, Brightness.light) => fajrClayLightColors,
    },
    space: tadabrSpace,
    radius: tadabrRadius,
    text: tadabrText,
    cardShadow: const [tadabrCardShadow],
  );

  final Brightness brightness;
  final TadabrBrand brand;
  final TadabrColorTokens color;
  final TadabrSpaceTokens space;
  final TadabrRadiusTokens radius;
  final TadabrTextTokens text;
  final List<BoxShadow> cardShadow;

  @override
  TadabrTokens copyWith({Brightness? brightness}) =>
      TadabrTokens.of(brightness ?? this.brightness, brand: brand);

  /// Colours animate between light and dark; everything else is shared.
  @override
  TadabrTokens lerp(TadabrTokens? other, double t) {
    if (other == null) return this;
    final c = color, o = other.color;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TadabrTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      brand: t < 0.5 ? brand : other.brand,
      color: TadabrColorTokens(
        bg: l(c.bg, o.bg),
        surface: l(c.surface, o.surface),
        ink: l(c.ink, o.ink),
        muted: l(c.muted, o.muted),
        line: l(c.line, o.line),
        accent: l(c.accent, o.accent),
        onaccent: l(c.onaccent, o.onaccent),
        accentsoft: l(c.accentsoft, o.accentsoft),
        gold: l(c.gold, o.gold),
        goldhi: l(c.goldhi, o.goldhi),
        goldsoft: l(c.goldsoft, o.goldsoft),
        goldink: l(c.goldink, o.goldink),
        hero1: l(c.hero1, o.hero1),
        hero2: l(c.hero2, o.hero2),
        onhero: l(c.onhero, o.onhero),
      ),
      space: space,
      radius: radius,
      text: text,
      cardShadow: cardShadow,
    );
  }
}

extension TadabrTokensContext on BuildContext {
  /// The current Tadabr tokens. Requires a theme built by `TadabrTheme.build`.
  TadabrTokens get tokens => Theme.of(this).extension<TadabrTokens>()!;
}
