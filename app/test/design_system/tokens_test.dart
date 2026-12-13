import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/design_system/tokens.g.dart';

import '../../tool/gen_tokens.dart' as gen;

void main() {
  final json = jsonDecode(
    File(gen.tokensJsonPath).readAsStringSync(),
  ) as Map<String, dynamic>;

  test('tokens JSON has the full Figma set', () {
    final color = json['color'] as Map<String, dynamic>;
    var colours = 0;
    for (final brand in color.values) {
      for (final mode in (brand as Map<String, dynamic>).values) {
        colours += (mode as Map<String, dynamic>).length;
      }
    }
    expect(colours, 60, reason: '15 roles x 2 brands x 2 modes');
    final type = json['typography'] as Map<String, dynamic>;
    expect(
      (type['tahajjud'] as Map).length + (type['fajrClay'] as Map).length,
      24,
    );
  });

  test(
    'generated Dart matches the JSON (run tool/gen_tokens.dart if this fails)',
    () {
      final expected = gen.generateTokens(json);
      final actual = File(gen.generatedPath).readAsStringSync();
      expect(actual, expected);
    },
  );

  test('spot checks against Figma values', () {
    expect(tadabrLightColors.accent, const Color(0xFF4B3FA8));
    expect(tadabrDarkColors.accent, const Color(0xFFA99DFF));
    expect(tadabrDarkColors.bg, const Color(0xFF0E0D19));
    expect(tadabrRadius.button, 16);
    expect(tadabrSpace.gutter, 24);
    expect(tadabrText.bodyL.fontFamily, 'Figtree');
    expect(tadabrText.bodyL.fontSize, 17);
    expect(tadabrText.displayXL.fontFamily, 'DM Serif Display');
    expect(tadabrText.arabicL.fontFamily, 'Scheherazade New');
    expect(tadabrCardShadow.blurRadius, 20);
  });
}
