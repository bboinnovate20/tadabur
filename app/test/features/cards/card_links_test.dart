import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Offset, TextField;
import 'package:tadabr/app/app.dart';
import 'package:tadabr/app/router.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/cards/card_links.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

import '../../helpers/app_harness.dart';

const _done = OnboardingAnswers(completed: true, name: 'Aisha');

CardItemDraftLike _own(String body, {int repeat = 1}) => (
  kind: 'own',
  ref: '',
  ayahFrom: null,
  ayahTo: null,
  title: 'For my parents',
  body: body,
  repeat: repeat,
);

typedef CardItemDraftLike = ({
  String kind,
  String ref,
  int? ayahFrom,
  int? ayahTo,
  String title,
  String body,
  int repeat,
});

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('codes are read however they are typed', () {
    expect(normalCardCode(' abcd-efgh '), 'ABCDEFGH');
    expect(normalCardCode('ABCDEFG0'), isNull); // no 0: it reads as O
    expect(normalCardCode('ABC'), isNull);
    expect(prettyCardCode('ABCDEFGH'), 'ABCD-EFGH');
  });

  testWidgets('a sent card opens from its link, and is added once, as a copy', (
    tester,
  ) async {
    final api = MemoryCardLinksApi();
    final code = await api.send(
      device: 'phone-aaaaaaaa',
      name: 'Evening duas',
      from: 'Ibrahim',
      items: [_own('O Allah, forgive them', repeat: 3)],
    );
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        cardLinksApiProvider.overrideWithValue(api),
        cardLinksEnabledProvider.overrideWithValue(true),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TadabrApp)),
    );
    final router = container.read(routerProvider);

    // As tadabr://card/<code> arrives, typed in lower case with a dash.
    unawaited(
      router.push(
        '/card/${code.substring(0, 4).toLowerCase()}-${code.substring(4)}',
      ),
    );
    await _settle(tester);
    expect(find.text('Ibrahim sent you a dua card'), findsOneWidget);
    expect(find.text('Evening duas'), findsOneWidget);
    expect(find.text('O Allah, forgive them'), findsOneWidget);

    await tester.tap(find.text('Add to my cards'));
    await _settle(tester);
    // The routine sheet offers to put it on a goal; close it.
    await tester.tapAt(const Offset(20, 60));
    await _settle(tester);
    final db = container.read(userDbProvider);
    final cards = await tester.runAsync(() => db.select(db.duaCards).get());
    expect(cards!.single.name, 'Evening duas');
    expect(cards.single.fromName, 'Ibrahim');
    expect(find.textContaining('From Ibrahim'), findsOneWidget);

    // The same link again shows that card, not a second copy.
    unawaited(router.push('/card/$code'));
    await _settle(tester);
    expect(find.text('Add to my cards'), findsNothing);
    expect(find.text('Open card'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a code that is not a card says so', (tester) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        cardLinksApiProvider.overrideWithValue(MemoryCardLinksApi()),
        cardLinksEnabledProvider.overrideWithValue(true),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TadabrApp)),
    );
    unawaited(container.read(routerProvider).push('/card/ZZZZZZZZ'));
    await _settle(tester);
    expect(find.text('No card has this code.'), findsOneWidget);
    expect(find.text('Add to my cards'), findsNothing);
  });

  testWidgets('Dua cards offers Add with a code, which opens the card', (
    tester,
  ) async {
    final api = MemoryCardLinksApi();
    final code = await api.send(
      device: 'phone-aaaaaaaa',
      name: 'Evening duas',
      from: '',
      items: [_own('Ameen')],
    );
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        cardLinksApiProvider.overrideWithValue(api),
        cardLinksEnabledProvider.overrideWithValue(true),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TadabrApp)),
    );
    unawaited(container.read(routerProvider).push('/cards'));
    await _settle(tester);
    await tester.tap(find.text('Add with a code'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), prettyCardCode(code));
    await tester.pump();
    await tester.tap(find.text('Open'));
    await _settle(tester);
    expect(find.text('A dua card for you'), findsOneWidget);
    expect(find.text('Evening duas'), findsOneWidget);
  });
}
