import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_concierge_page.dart';
import 'package:hotel_reservation_app/services/ai_service.dart';

import 'fakes.dart';

Future<void> ask(WidgetTester tester, AiService service, String q) async {
  await tester.pumpWidget(MaterialApp(home: AiConciergePage(service: service)));
  await tester.enterText(find.byType(TextField), q);
  await tester.tap(find.text('Ask'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty state shows a hint', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AiConciergePage(service: FakeAiService())),
    );
    expect(
      find.text('Ask the Gemini concierge anything about your stay.'),
      findsOneWidget,
    );
  });

  testWidgets('success shows the question and the answer', (tester) async {
    final ai = FakeAiService(answer: 'Visit the Kuching Waterfront.');
    await ask(tester, ai, 'Where can I go tonight?');

    expect(ai.prompts, ['Where can I go tonight?']);
    expect(find.text('Q: Where can I go tonight?'), findsOneWidget);
    expect(find.text('Visit the Kuching Waterfront.'), findsOneWidget);
  });

  testWidgets('an error shows the message and a retry button', (tester) async {
    await ask(tester, FakeAiService(error: AiException('Boom')), 'Hi');

    expect(find.text('Boom'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a timeout shows the timeout message', (tester) async {
    await ask(
      tester,
      FakeAiService(error: AiException('The AI took too long. Try again.')),
      'Hi',
    );
    expect(find.text('The AI took too long. Try again.'), findsOneWidget);
  });

  testWidgets('an unknown error shows a safe message', (tester) async {
    await ask(tester, FakeAiService(error: StateError('x')), 'Hi');
    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  testWidgets('an empty question is not sent', (tester) async {
    final ai = FakeAiService(answer: 'unused');
    await ask(tester, ai, '   ');

    expect(ai.prompts, isEmpty);
    expect(find.text('Type a question first.'), findsOneWidget);
  });

  group('withBackoff', () {
    test('retries after a rate limit, then succeeds', () async {
      var calls = 0;
      final result = await withBackoff(() async {
        calls++;
        if (calls < 3) throw RateLimitException();
        return 'ok';
      }, firstDelay: Duration.zero);

      expect(result, 'ok');
      expect(calls, 3);
    });

    test('gives up after the last retry', () async {
      var calls = 0;
      await expectLater(
        withBackoff(
          () async {
            calls++;
            throw RateLimitException();
          },
          retries: 2,
          firstDelay: Duration.zero,
        ),
        throwsA(isA<RateLimitException>()),
      );
      expect(calls, 3);
    });

    test('exceptions show their message', () {
      expect(RateLimitException().toString(), contains('Too many requests'));
    });
  });
}
