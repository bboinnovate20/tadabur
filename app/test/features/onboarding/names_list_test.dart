// Checks on the shipped reviewed list (assets/fixtures/names.json).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tadabr/features/onboarding/name_meaning/name_meanings.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

import '../../helpers/app_harness.dart';

void main() {
  final names = ReviewedName.parse(
    jsonDecode(File('assets/fixtures/names.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final directory = NameDirectory(names);

  test('no spelling leads to two different names', () {
    final owner = <String, String>{};
    final clashes = <String>[];
    for (final n in names) {
      for (final s in n.spellings) {
        final key = normaliseName(s);
        final other = owner.putIfAbsent(key, () => n.arabic);
        if (other != n.arabic) clashes.add('$s: $other / ${n.arabic}');
      }
    }
    expect(clashes, isEmpty);
  });

  test('West African and Arabic spellings find their name', () {
    const cases = {
      'Aishat': 'عائشة',
      'Aishatu': 'عائشة',
      'Hadiza': 'خديجة',
      'Fatoumata': 'فاطمة',
      'Fatimat': 'فاطمة',
      'Mamadou': 'محمد',
      'Abdullahi': 'عبد الله',
      'Ibraheem': 'إبراهيم',
      'Ibrohim': 'إبراهيم',
      'Hauwa': 'حواء',
      'Rukayat': 'رقية',
      'Sekinat': 'سكينة',
      'Kudirat': 'قدرة',
      'Lawal': 'الأول',
      'Rilwan': 'رضوان',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(directory.lookUp(key)?.arabic, value, reason: key);
    }
  });

  test('every shipped entry has an Arabic name and a meaning', () {
    expect(names, hasLength(200));
    for (final n in names) {
      expect(n.arabic.trim(), isNotEmpty);
      expect(n.meaning.trim(), isNotEmpty, reason: n.arabic);
      for (final s in n.sources) {
        expect(s, contains('https://shamela.ws/'), reason: n.arabic);
      }
    }
  });

  testWidgets('typing Hadiza in onboarding shows the meaning of Khadijah', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: const OnboardingAnswers(step: OnboardingStep.name),
      overrides: [nameDirectoryProvider.overrideWithValue(directory)],
    );
    await tester.enterText(find.byType(TextField), 'Hadiza');
    await tester.pump();
    await tester.tap(find.widgetWithText(InkWell, 'Continue'));
    await tester.pumpAndSettle();
    // The guide walks in, then the meaning is told (delayed effects).
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('خديجة'), findsOneWidget);
    expect(find.text(directory.lookUp('Hadiza')!.meaning), findsOneWidget);
  });
}
