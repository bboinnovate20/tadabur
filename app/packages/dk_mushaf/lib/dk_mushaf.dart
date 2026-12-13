/// Justified, tajweed-coloured Madinah mushaf pages drawn with DigitalKhatt's
/// HarfBuzz fork through FFI.
library;

export 'src/ayah_spans.dart' show AyahSpan, ayahSpansOfPage;
export 'src/dk_paragraph.dart' show DkLine, DkParagraph;
export 'src/dk_shaper.dart' show DkShaper, ShapedGlyph, digitalKhattFontAsset;
export 'src/mushaf_page_painter.dart'
    show
        LineKind,
        MushafPagePainter,
        kindOf,
        mushafColourAt,
        pageWidthInFontUnits,
        paintMushafPage;

/// Asset key of the page 293 fixture (DigitalKhatt's 1441 Madinah text, a JSON
/// list of 15 lines). For debug screens and tests only.
const page293FixtureAsset = 'packages/dk_mushaf/assets/fixtures/page293.json';
