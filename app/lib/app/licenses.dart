import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../design_system/fonts.dart';

/// Adds the licences of bundled fonts and native code to the app's licence page.
void registerBundledLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final font in tadabrFonts) {
      final text = await rootBundle.loadString(font.licenceAsset);
      yield LicenseEntryWithLineBreaks([font.family], text);
    }
    yield LicenseEntryWithLineBreaks(
      ['DigitalKhatt font'],
      await rootBundle.loadString(
        'packages/dk_mushaf/assets/fonts/digitalkhatt-NOTICE.txt',
      ),
    );
    yield LicenseEntryWithLineBreaks(
      ['HarfBuzz (DigitalKhatt fork)'],
      await rootBundle.loadString(
        'packages/dk_mushaf/third_party/harfbuzz/COPYING',
      ),
    );
  });
}
