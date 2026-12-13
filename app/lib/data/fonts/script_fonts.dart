/// Quran script fonts that download on demand (SPEC-catalog.md "Script fonts").
///
/// Each file is pinned by size and SHA-256, so a changed or corrupted download
/// is rejected instead of drawing wrong letters.
class ScriptFontFile {
  const ScriptFontFile({
    required this.family,
    required this.url,
    required this.sha256,
    required this.sizeBytes,
  });

  /// Family name the font is registered under with Flutter's FontLoader.
  final String family;
  final Uri url;
  final String sha256;
  final int sizeBytes;
}

enum ScriptAvailability {
  /// Can be downloaded and shown.
  available,

  /// Debug preview only: the licence must be cleared before it ships.
  previewOnly,

  /// No font source yet.
  unavailable,
}

class ScriptFont {
  const ScriptFont({
    required this.id,
    required this.name,
    required this.description,
    required this.credit,
    required this.availability,
    this.files = const [],
    this.note,
  });

  final String id;
  final String name;
  final String description;
  final String credit;
  final ScriptAvailability availability;
  final List<ScriptFontFile> files;
  final String? note;

  int get sizeBytes => files.fold(0, (sum, f) => sum + f.sizeBytes);
}

/// Family name for a QCF V4 Tajweed page font. Each mushaf page has its own font.
String v4PageFamily(int page) => 'QCF4_P${page.toString().padLeft(3, '0')}';

final scriptFonts = <ScriptFont>[
  ScriptFont(
    id: 'tajweed-v4',
    name: 'Tajweed (QCF V4)',
    description: 'Madani page with tajweed colours, one font per page',
    credit:
        'Quran Foundation · fonts © King Fahd Glorious Quran Printing Complex',
    availability: ScriptAvailability.available,
    note: 'Demo downloads page 1 only. The app fetches each page’s font as you read.',
    files: [
      ScriptFontFile(
        family: v4PageFamily(1),
        url: Uri.parse(
          'https://quran.com/fonts/quran/hafs/v4/colrv1/ttf/p1.ttf',
        ),
        sha256:
            'c698d2ba6b326a0d4a6b00c40581149127cd357092f2cd34f2d216fb8123462a',
        sizeBytes: 81796,
      ),
    ],
  ),
  const ScriptFont(
    id: 'indonesia',
    name: 'Indonesia (LPMQ Isep Misbah)',
    description: 'Mushaf Standar Indonesia',
    credit: 'Kemenag RI / LPMQ · calligrapher Isep Misbah',
    availability: ScriptAvailability.unavailable,
    note: 'No official download link found yet. Needs the font file from LPMQ.',
  ),
];
