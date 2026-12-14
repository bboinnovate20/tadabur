import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/hadith/dua_text.dart';

void main() {
  test('short lines are joined', () {
    expect(
      flowDua(
        'You created me and I am your slave.\nI keep Your covenant,\nand',
      ),
      'You created me and I am your slave. I keep Your covenant, and',
    );
  });

  test('paragraphs, notes, colons and numbered steps keep their line', () {
    for (final s in [
      'One.\n\nTwo.',
      'Glory is to Allah.\n(Recite three times in Arabic.)',
      'and say:\n"O Allah"',
      'Spit to your left (three times).1\nSeek refuge in Allah',
    ]) {
      expect(flowDua(s), s);
    }
  });

  test('words that open with a bracket still flow', () {
    expect(
      flowDua('we obey.\n(We seek) Your Forgiveness'),
      'we obey. (We seek) Your Forgiveness',
    );
  });

  test('Arabic loses its stretching, not its letters or marks', () {
    expect(flowDuaArabic('عَبْـدُك\nوَأَنا عَلـى'), 'عَبْدُك وَأَنا عَلى');
    expect(flowDuaArabic('فَاغْفـِرْ'), 'فَاغْفِرْ');
    expect(flowDuaArabic('رَحْمَـٰن'), 'رَحْمَـٰن');
  });
}
