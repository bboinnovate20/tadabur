import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/hadith/hadith_text.dart';
import 'package:tadabr/features/hadith/hadith_reading.dart';

void main() {
  test('lines cut by the old fixed width are joined', () {
    // Al-Adab al-Mufrad 1200, as sunnah.com gives it.
    const text =
        'Ibn \'Umar said, "The Messenger of Allah, may Allah bless him and\n'
        'grant him peace, did not omit saying the following words in the morning\n'
        "and evening: 'O Allah, I ask you for well-being in this world and the\n"
        'Next. O Allah, I ask you for forgiveness.';
    expect(joinLines(text), isNot(contains('\n')));
    expect(joinLines(text), contains('bless him and grant him peace'));
    expect(joinLines(text), contains('world and the Next. O Allah'));
  });

  test('a new speaker and the source keep their own line', () {
    expect(
      joinLines('They said, "Yes."\nThen he went.\n[Muslim].'),
      'They said, "Yes."\nThen he went.\n[Muslim].',
    );
  });

  test('a read hadith names its book', () {
    expect(bookOfRead('read:bukhari:105270'), 'bukhari');
    expect(bookOfRead('hadith'), isNull);
    expect(bookOfRead('card:3'), isNull);
  });
}
