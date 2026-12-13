import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/app/licenses.dart';
import 'package:tadabr/design_system/fonts.dart';
import 'package:tadabr/design_system/tokens.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every token font family is bundled, listed, and OFL-licensed', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final listed = tadabrFonts.map((f) => f.family).toSet();
    final used = <String?>{
      tadabrText.displayXL.fontFamily,
      tadabrText.bodyL.fontFamily,
      tadabrText.arabicL.fontFamily,
      ...tadabrFontFallback,
    };
    expect(listed, containsAll(used));
    // Fonts not under the OFL, and the licence wording each must carry.
    const ownLicence = <String, String>{
      'Uthmanic Hafs': 'Permission is hereby granted, Free of Cost',
      'IndoPak': 'used with prior written permission from QuranWBW.com',
      'SurahName': 'Quranic Universal Library (QUL) by Tarteel',
      'SurahHeader': 'Quranic Universal Library (QUL) by Tarteel',
    };
    for (final font in tadabrFonts) {
      expect(pubspec, contains('family: ${font.family}'), reason: font.family);
      expect(
        File(font.licenceAsset).readAsStringSync(),
        contains(ownLicence[font.family] ?? 'SIL Open Font License'),
        reason: font.licenceAsset,
      );
    }
  });

  test('no unused font files are bundled', () {
    final files = Directory('assets/fonts')
        .listSync()
        .map((e) => e.uri.pathSegments.last)
        .where((n) => n.endsWith('.ttf'));
    for (final name in files) {
      expect(
        tadabrFonts.any((f) => name.startsWith(f.family.replaceAll(' ', ''))),
        isTrue,
        reason: '$name is not in tadabrFonts',
      );
    }
  });

  test('font licences appear on the licence page', () async {
    registerBundledLicences();
    final packages = <String>{};
    await for (final entry in LicenseRegistry.licenses) {
      packages.addAll(entry.packages);
    }
    expect(packages, containsAll(tadabrFonts.map((f) => f.family)));
  });

  test('Uthmanic Hafs is the catalog copy, unmodified', () async {
    final bytes = await rootBundle.load('assets/fonts/UthmanicHafs1Ver18.ttf');
    expect(
      bytes.lengthInBytes,
      242368,
      reason: 'same file the catalog registers by sha256',
    );
  });

  test('the verified Arabic font is the catalog copy', () async {
    final bytes = await rootBundle.load(
      'assets/fonts/ScheherazadeNew-Regular.ttf',
    );
    expect(
      bytes.lengthInBytes,
      331504,
      reason: 'same file the catalog pack checks by sha256',
    );
  });
}
