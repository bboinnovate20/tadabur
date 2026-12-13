// Generates lib/design_system/tokens.g.dart from design/tokens/tadabr.tokens.json.
//
//   dart run tool/gen_tokens.dart          (run from app/)
//
// The JSON is exported from Figma (see design/tokens/README.md) and holds both
// Figma brands. The app is built from Tahajjud (light and dark); Fajr Clay's
// colours are also generated, for the theme picker (7 Dec 2026).
// Never edit the generated file by hand; test/design_system/tokens_test.dart
// fails if it drifts.
import 'dart:convert';
import 'dart:io';

const tokensJsonPath = '../design/tokens/tadabr.tokens.json';
const generatedPath = 'lib/design_system/tokens.g.dart';

/// The Figma brand the app is built from.
const appBrand = 'tahajjud';

const _colorRoles = [
  'bg', 'surface', 'ink', 'muted', 'line', 'accent', 'onaccent', 'accentsoft', //
  'gold', 'goldhi', 'goldsoft', 'goldink', 'hero1', 'hero2', 'onhero',
];
const _spaceKeys = ['xs', 's', 'm', 'l', 'xl', 'gutter'];
const _radiusKeys = ['card', 'button', 'pill'];
const _textKeys = [
  'displayXL', 'displayL', 'displayM', 'bodyL', 'bodyM', 'labelL', 'labelM', //
  'caption', 'overline', 'arabicXL', 'arabicL', 'arabicM',
];
const _modes = ['light', 'dark'];

String _color(String hex) {
  final h = hex.replaceFirst('#', '').toUpperCase();
  if (h.length == 6) return 'Color(0xFF$h)';
  if (h.length == 8) return 'Color(0x${h.substring(6)}${h.substring(0, 6)})';
  throw FormatException('bad colour $hex');
}

String _num(num v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
String _cap(String s) => s[0].toUpperCase() + s.substring(1);

Map<String, dynamic> _map(Object? o, String what) =>
    o is Map<String, dynamic> ? o : throw FormatException('missing $what');

void _class(StringBuffer b, String doc, String name, String type, List<String> keys) {
  b
    ..writeln('/// $doc')
    ..writeln('class $name {')
    ..writeln('  const $name({${keys.map((k) => 'required this.$k').join(', ')}});');
  for (final k in keys) {
    b.writeln('  final $type $k;');
  }
  b
    ..writeln('}')
    ..writeln();
}

/// Builds the Dart source for the given decoded tokens JSON.
String generateTokens(Map<String, dynamic> json) {
  final b = StringBuffer()
    ..writeln('// GENERATED FILE. Do not edit by hand.')
    ..writeln('// Source: design/tokens/tadabr.tokens.json (exported from Figma), brand "$appBrand".')
    ..writeln('// Regenerate: dart run tool/gen_tokens.dart')
    ..writeln()
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln()
    ..writeln('/// Fallback for transliteration letters (ʿ ʾ ḥ ẓ) missing from the Latin fonts.')
    ..writeln("const tadabrFontFallback = <String>['TadabrTranslit'];")
    ..writeln();
  _class(b, 'Colour roles from the Figma "Tadabur colour" variables.', 'TadabrColorTokens', 'Color', _colorRoles);
  _class(b, 'Spacing from the Figma "Tadabur size" variables.', 'TadabrSpaceTokens', 'double', _spaceKeys);
  _class(b, 'Corner radii from the Figma "Tadabur size" variables.', 'TadabrRadiusTokens', 'double', _radiusKeys);
  _class(b, 'Type styles from the Figma text styles (colour is applied by the theme).', 'TadabrTextTokens', 'TextStyle', _textKeys);

  // The app brand's colours, then Fajr Clay's (a theme the person can pick).
  for (final (brand, prefix) in [(appBrand, 'tadabr'), ('fajrClay', 'fajrClay')]) {
  final colors = _map(_map(json['color'], 'color')[brand], 'color.$brand');
  for (final mode in _modes) {
    final set = _map(colors[mode], 'color.$brand.$mode');
    b.writeln('const $prefix${_cap(mode)}Colors = TadabrColorTokens(');
    for (final r in _colorRoles) {
      b.writeln('  $r: ${_color(_map(set[r], 'colour $mode.$r')[r'$value'] as String)},');
    }
    b
      ..writeln(');')
      ..writeln();
  }
  }

  double dimension(Object? t, String what) => (_map(_map(t, what)[r'$value'], what)['value'] as num).toDouble();

  final space = _map(_map(json['space'], 'space')[appBrand], 'space.$appBrand');
  b.writeln('const tadabrSpace = TadabrSpaceTokens(');
  for (final k in _spaceKeys) {
    b.writeln('  $k: ${_num(dimension(space[k], 'space.$k'))},');
  }
  b
    ..writeln(');')
    ..writeln();

  final radius = _map(_map(json['radius'], 'radius')[appBrand], 'radius.$appBrand');
  b.writeln('const tadabrRadius = TadabrRadiusTokens(');
  for (final k in _radiusKeys) {
    b.writeln('  $k: ${_num(dimension(radius[k], 'radius.$k'))},');
  }
  b
    ..writeln(');')
    ..writeln();

  final type = _map(_map(json['typography'], 'typography')[appBrand], 'typography.$appBrand');
  b.writeln('const tadabrText = TadabrTextTokens(');
  for (final k in _textKeys) {
    final v = _map(_map(type[k], 'typography.$k')[r'$value'], 'typography.$k');
    final size = (_map(v['fontSize'], 'fontSize')['value'] as num).toDouble();
    final ls = (_map(v['letterSpacing'], 'letterSpacing')['value'] as num).toDouble();
    b.writeln("  $k: TextStyle(fontFamily: '${v['fontFamily']}', fontWeight: FontWeight.w${v['fontWeight']}, "
        'fontSize: ${_num(size)}, height: ${v['lineHeight']}, letterSpacing: ${_num(ls)}, '
        'fontFamilyFallback: tadabrFontFallback),');
  }
  b
    ..writeln(');')
    ..writeln();

  final card = _map(_map(_map(json['shadow'], 'shadow')['card'], 'shadow.card')[r'$value'], 'shadow.card');
  double px(String k) => (_map(card[k], k)['value'] as num).toDouble();
  b
    ..writeln('/// Figma effect style `Elevation/Card`.')
    ..writeln('const tadabrCardShadow = BoxShadow(color: ${_color(card['color'] as String)}, '
        'offset: Offset(${_num(px('offsetX'))}, ${_num(px('offsetY'))}), blurRadius: ${_num(px('blur'))}, '
        'spreadRadius: ${_num(px('spread'))});');
  return b.toString();
}

void main() {
  final json = jsonDecode(File(tokensJsonPath).readAsStringSync()) as Map<String, dynamic>;
  File(generatedPath)
    ..createSync(recursive: true)
    ..writeAsStringSync(generateTokens(json));
  stdout.writeln('wrote $generatedPath');
}
