// GENERATED FILE. Do not edit by hand.
// Source: design/tokens/tadabr.tokens.json (exported from Figma), brand "tahajjud".
// Regenerate: dart run tool/gen_tokens.dart

import 'package:flutter/painting.dart';

/// Fallback for transliteration letters (ʿ ʾ ḥ ẓ) missing from the Latin fonts.
const tadabrFontFallback = <String>['TadabrTranslit'];

/// Colour roles from the Figma "Tadabur colour" variables.
class TadabrColorTokens {
  const TadabrColorTokens({required this.bg, required this.surface, required this.ink, required this.muted, required this.line, required this.accent, required this.onaccent, required this.accentsoft, required this.gold, required this.goldhi, required this.goldsoft, required this.goldink, required this.hero1, required this.hero2, required this.onhero});
  final Color bg;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;
  final Color accent;
  final Color onaccent;
  final Color accentsoft;
  final Color gold;
  final Color goldhi;
  final Color goldsoft;
  final Color goldink;
  final Color hero1;
  final Color hero2;
  final Color onhero;
}

/// Spacing from the Figma "Tadabur size" variables.
class TadabrSpaceTokens {
  const TadabrSpaceTokens({required this.xs, required this.s, required this.m, required this.l, required this.xl, required this.gutter});
  final double xs;
  final double s;
  final double m;
  final double l;
  final double xl;
  final double gutter;
}

/// Corner radii from the Figma "Tadabur size" variables.
class TadabrRadiusTokens {
  const TadabrRadiusTokens({required this.card, required this.button, required this.pill});
  final double card;
  final double button;
  final double pill;
}

/// Type styles from the Figma text styles (colour is applied by the theme).
class TadabrTextTokens {
  const TadabrTextTokens({required this.displayXL, required this.displayL, required this.displayM, required this.bodyL, required this.bodyM, required this.labelL, required this.labelM, required this.caption, required this.overline, required this.arabicXL, required this.arabicL, required this.arabicM});
  final TextStyle displayXL;
  final TextStyle displayL;
  final TextStyle displayM;
  final TextStyle bodyL;
  final TextStyle bodyM;
  final TextStyle labelL;
  final TextStyle labelM;
  final TextStyle caption;
  final TextStyle overline;
  final TextStyle arabicXL;
  final TextStyle arabicL;
  final TextStyle arabicM;
}

const tadabrLightColors = TadabrColorTokens(
  bg: Color(0xFFF3F2F8),
  surface: Color(0xFFFFFFFF),
  ink: Color(0xFF1C1A33),
  muted: Color(0xFF6A6788),
  line: Color(0xFFE1DFEC),
  accent: Color(0xFF4B3FA8),
  onaccent: Color(0xFFFFFFFF),
  accentsoft: Color(0xFFE9E6F8),
  gold: Color(0xFFC9A44C),
  goldhi: Color(0xFFF0D894),
  goldsoft: Color(0xFFF4EDD6),
  goldink: Color(0xFF6F561A),
  hero1: Color(0xFF1B1640),
  hero2: Color(0xFF41348A),
  onhero: Color(0xFFF5F2FF),
);

const tadabrDarkColors = TadabrColorTokens(
  bg: Color(0xFF0E0D19),
  surface: Color(0xFF17152A),
  ink: Color(0xFFECEAF7),
  muted: Color(0xFF9D99BF),
  line: Color(0xFF2A2745),
  accent: Color(0xFFA99DFF),
  onaccent: Color(0xFF16123A),
  accentsoft: Color(0xFF221F3D),
  gold: Color(0xFFE2C06B),
  goldhi: Color(0xFFF6E2A8),
  goldsoft: Color(0xFF2C2717),
  goldink: Color(0xFFEBD08A),
  hero1: Color(0xFF0F0C26),
  hero2: Color(0xFF2D2366),
  onhero: Color(0xFFF3F0FF),
);

const fajrClayLightColors = TadabrColorTokens(
  bg: Color(0xFFFAF5EF),
  surface: Color(0xFFFFFFFF),
  ink: Color(0xFF2B1B12),
  muted: Color(0xFF7B675A),
  line: Color(0xFFEADFD4),
  accent: Color(0xFF9A4317),
  onaccent: Color(0xFFFFFFFF),
  accentsoft: Color(0xFFF6E6D8),
  gold: Color(0xFFC9962B),
  goldhi: Color(0xFFF1CF77),
  goldsoft: Color(0xFFF7EBCB),
  goldink: Color(0xFF7A5310),
  hero1: Color(0xFF6B220A),
  hero2: Color(0xFFB65C1A),
  onhero: Color(0xFFFFF6EC),
);

const fajrClayDarkColors = TadabrColorTokens(
  bg: Color(0xFF17110D),
  surface: Color(0xFF221913),
  ink: Color(0xFFF3E8DE),
  muted: Color(0xFFB39E8E),
  line: Color(0xFF3A2C22),
  accent: Color(0xFFE7925A),
  onaccent: Color(0xFF2B1307),
  accentsoft: Color(0xFF33231A),
  gold: Color(0xFFD3A23C),
  goldhi: Color(0xFFF3D48A),
  goldsoft: Color(0xFF3A2D16),
  goldink: Color(0xFFF0CF83),
  hero1: Color(0xFF4A1707),
  hero2: Color(0xFF93460F),
  onhero: Color(0xFFFFF3E6),
);

const tadabrSpace = TadabrSpaceTokens(
  xs: 4,
  s: 8,
  m: 12,
  l: 16,
  xl: 24,
  gutter: 24,
);

const tadabrRadius = TadabrRadiusTokens(
  card: 16,
  button: 16,
  pill: 999,
);

const tadabrText = TadabrTextTokens(
  displayXL: TextStyle(fontFamily: 'DM Serif Display', fontWeight: FontWeight.w400, fontSize: 34, height: 1.1765, letterSpacing: -0.5, fontFamilyFallback: tadabrFontFallback),
  displayL: TextStyle(fontFamily: 'DM Serif Display', fontWeight: FontWeight.w400, fontSize: 28, height: 1.2143, letterSpacing: -0.3, fontFamilyFallback: tadabrFontFallback),
  displayM: TextStyle(fontFamily: 'DM Serif Display', fontWeight: FontWeight.w400, fontSize: 22, height: 1.2727, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  bodyL: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w400, fontSize: 17, height: 1.4118, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  bodyM: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w400, fontSize: 15, height: 1.4, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  labelL: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w600, fontSize: 16, height: 1.25, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  labelM: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w600, fontSize: 14, height: 1.2857, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  caption: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w400, fontSize: 13, height: 1.3846, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  overline: TextStyle(fontFamily: 'Figtree', fontWeight: FontWeight.w600, fontSize: 12, height: 1.3333, letterSpacing: 0.6, fontFamilyFallback: tadabrFontFallback),
  arabicXL: TextStyle(fontFamily: 'Scheherazade New', fontWeight: FontWeight.w400, fontSize: 40, height: 1.8, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  arabicL: TextStyle(fontFamily: 'Scheherazade New', fontWeight: FontWeight.w400, fontSize: 30, height: 1.8667, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
  arabicM: TextStyle(fontFamily: 'Scheherazade New', fontWeight: FontWeight.w400, fontSize: 22, height: 1.8182, letterSpacing: 0, fontFamilyFallback: tadabrFontFallback),
);

/// Figma effect style `Elevation/Card`.
const tadabrCardShadow = BoxShadow(color: Color(0x141B1640), offset: Offset(0, 6), blurRadius: 20, spreadRadius: -6);
