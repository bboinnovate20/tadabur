/// Tafsir HTML from the pack, split into the three kinds of block it uses:
/// headings (`<h2>`), Arabic quotations (`<div class="arabic">`) and
/// paragraphs (`<p>`). Text is kept exactly as delivered; only tags and the
/// few HTML entities in the source are removed.
enum TafsirBlockKind { heading, arabic, paragraph }

typedef TafsirBlock = ({TafsirBlockKind kind, String text});

// Headings and paragraphs; a <div> only when it holds no paragraphs itself
// (a quotation), so a passage wrapped in one <div> still splits into its <p>s.
final _block = RegExp(
  r'<(h2|h3|p)([^>]*)>(.*?)</\1>|<(div)([^>]*)>((?:(?!<p[\s>]|<div).)*?)</div>',
  dotAll: true,
  caseSensitive: false,
);
final _tag = RegExp('<[^>]+>');

String _plain(String html) => html
    .replaceAll(_tag, '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&')
    .trim();

/// True when most letters are Arabic: some quotations arrive as `<p>`.
bool mostlyArabic(String s) {
  var arabic = 0, latin = 0;
  for (final r in s.runes) {
    if (r >= 0x0600 && r <= 0x06FF) {
      arabic++;
    } else if ((r | 0x20) >= 0x61 && (r | 0x20) <= 0x7A) {
      latin++;
    }
  }
  return arabic > 0 && arabic > latin * 4;
}

List<TafsirBlock> parseTafsir(String html) {
  final out = <TafsirBlock>[
    for (final m in _block.allMatches(html))
      if (_plain(m.group(3) ?? m.group(6)!) case final text
          when text.isNotEmpty)
        (
          kind: switch ((m.group(1) ?? m.group(4)!).toLowerCase()) {
            'h2' || 'h3' => TafsirBlockKind.heading,
            'div' when (m.group(5) ?? '').contains('arabic') =>
              TafsirBlockKind.arabic,
            _ when mostlyArabic(text) => TafsirBlockKind.arabic,
            _ => TafsirBlockKind.paragraph,
          },
          text: text,
        ),
  ];
  if (out.isNotEmpty) return out;
  // Plain text (no tags at all): one paragraph per line.
  return [
    for (final line in _plain(html).split(RegExp(r'\n\s*')))
      if (line.trim().isNotEmpty)
        (
          kind: mostlyArabic(line)
              ? TafsirBlockKind.arabic
              : TafsirBlockKind.paragraph,
          text: line.trim(),
        ),
  ];
}

/// Arabic letters only, without marks, alef and hamza forms, so the tafsir's
/// older spelling of a quotation (e.g. أَصْحَبَ) still meets the ayah's text
/// (أَصْحَابَ).
String arabicSkeleton(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if (r < 0x0621 || r > 0x064A) continue; // letters only
    if ('اأإآءؤئ'.contains(ch)) continue;
    b.write(switch (ch) {
      'ى' => 'ي',
      'ة' => 'ه',
      _ => ch,
    });
  }
  return b.toString();
}

/// The index of the block where the tafsir starts explaining [ayahText]: the
/// first Arabic quotation that opens with the same words. Null if none
/// matches (then the passage is read from the top).
int? anchorFor(List<TafsirBlock> blocks, String ayahText) {
  final target = arabicSkeleton(ayahText);
  if (target.length < 6) return null;
  final head = target.substring(0, target.length < 14 ? target.length : 14);
  for (final (i, b) in blocks.indexed) {
    if (b.kind != TafsirBlockKind.arabic) continue;
    final q = arabicSkeleton(b.text);
    if (q.length >= 6 && (q.startsWith(head) || head.startsWith(q))) return i;
  }
  return null;
}
