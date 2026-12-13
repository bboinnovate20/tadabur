import 'package:flutter/painting.dart';

/// A font bundled with the app: what it's for, its weights, and its licence.
/// The design-system screen and the licence page both read this list.
class TadabrFont {
  const TadabrFont({
    required this.family,
    required this.role,
    required this.weights,
    required this.licenceAsset,
    required this.credit,
    this.arabic = false,
  });

  final String family;
  final String role;
  final List<FontWeight> weights;
  final String licenceAsset;
  final String credit;
  final bool arabic;
}

const tadabrFonts = <TadabrFont>[
  TadabrFont(
    family: 'DM Serif Display',
    role: 'Display XL / L / M (titles)',
    weights: [FontWeight.w400],
    licenceAsset: 'assets/fonts/DMSerifDisplay-OFL.txt',
    credit: '© Adobe (Source), Google · SIL OFL 1.1',
  ),
  TadabrFont(
    family: 'Figtree',
    role: 'Body, Label, Caption, Overline',
    weights: [FontWeight.w400, FontWeight.w600],
    licenceAsset: 'assets/fonts/Figtree-OFL.txt',
    credit: '© The Figtree Project Authors · SIL OFL 1.1',
  ),
  TadabrFont(
    family: 'Scheherazade New',
    role: 'Arabic XL / L / M (ayat, duas, hadith)',
    weights: [FontWeight.w400],
    licenceAsset: 'assets/fonts/ScheherazadeNew-OFL.txt',
    credit: '© SIL Global · SIL OFL 1.1',
    arabic: true,
  ),
  TadabrFont(
    family: 'Uthmanic Hafs',
    role: 'Quran text in QPC Hafs encoding (reading font option)',
    weights: [FontWeight.w400],
    licenceAsset: 'assets/fonts/UthmanicHafs-EULA.txt',
    credit: '© King Fahd Glorious Quran Printing Complex · KFGQPC EULA',
    arabic: true,
  ),
  TadabrFont(
    family: 'SurahName',
    role: 'Surah names in the surah list (QUL surah name font v2)',
    weights: [FontWeight.w400],
    licenceAsset: 'assets/fonts/QUL-SurahFonts-NOTICE.txt',
    credit: 'Quranic Universal Library (Tarteel)',
    arabic: true,
  ),
  TadabrFont(
    family: 'SurahHeader',
    role: 'Surah headers in the reader (QUL surah header font)',
    weights: [FontWeight.w400],
    licenceAsset: 'assets/fonts/QUL-SurahFonts-NOTICE.txt',
    credit: '© KFGQPC · via Quranic Universal Library (Tarteel)',
    arabic: true,
  ),
  TadabrFont(
    family: 'IndoPak',
    role: 'Quran text in QuranWBW IndoPak v5 (reading font option)',
    weights: [FontWeight.w400],
    licenceAsset: 'assets/fonts/IndoPak-NOTICE.txt',
    credit:
        'AlQuranNeo by QuranWBW.com (Ayman Siddiqui & R. Siddiqua) · '
        'used with prior written permission',
    arabic: true,
  ),
  TadabrFont(
    family: 'TadabrTranslit',
    role: 'Fallback for ʿ ʾ ḥ ẓ in transliteration',
    weights: [FontWeight.w400, FontWeight.w600],
    licenceAsset: 'assets/fonts/TadabrTranslit-NotoSans-OFL.txt',
    credit: 'Noto Sans subset, © The Noto Project Authors · SIL OFL 1.1',
  ),
];
