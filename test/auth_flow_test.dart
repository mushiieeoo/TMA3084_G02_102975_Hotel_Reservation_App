import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/app.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

import 'fakes.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<FakeAuthService> pumpApp(
  WidgetTester tester, {
  FakeAuthService? auth,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final fakeAuth = auth ?? FakeAuthService();
  await tester.pumpWidget(
    HotelApp(
      auth: fakeAuth,
      hotels: FakeHotelRepository(),
      ai: FakeAiService(answer: 'Try the Kuching Waterfront.'),
      location: FakeLocationService(),
    ),
  );
  await tester.pumpAndSettle();
  return fakeAuth;
}

void main() {
  testWidgets('signed out guests see the login page', (tester) async {
    await pumpApp(tester);
    expect(find.text('Guest Login'), findsOneWidget);
  });

  testWidgets('login checks empty fields', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
  });

  testWidgets('a valid login opens the booking form', (tester) async {
    await pumpApp(tester);

    await tester.enterText(field('Email'), 'guest@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.textContaining('guest@example.com'), findsOneWidget);
  });

  testWidgets('a wrong password shows a friendly message', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthService(
        error: AuthException(authMessageForCode('invalid-credential')),
      ),
    );

    await tester.enterText(field('Email'), 'guest@example.com');
    await tester.enterText(field('Password'), 'wrong12');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(find.text('Guest Login'), findsOneWidget);
  });

  testWidgets('sign-up checks that the passwords match', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('New guest? Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Email'), 'new@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.enterText(field('Confirm password'), 'secret2');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('sign-up creates the account and opens the booking form', (
    tester,
  ) async {
    final auth = await pumpApp(tester);
    await tester.tap(find.text('New guest? Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Email'), 'new@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.enterText(field('Confirm password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(auth.registered, ['new@example.com']);
    expect(find.text('Book a Room'), findsOneWidget);
  });

  testWidgets('sign-up shows the Firebase error message', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthService(
        error: AuthException(authMessageForCode('email-already-in-use')),
      ),
    );
    await tester.tap(find.text('New guest? Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Email'), 'taken@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.enterText(field('Confirm password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(
      find.text('An account already exists for that email.'),
      findsOneWidget,
    );
  });

  testWidgets('logout returns to the login page', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthService(
        signedIn: const AppUser(uid: 'u1', email: 'guest@example.com'),
      ),
    );
    expect(find.text('Book a Room'), findsOneWidget);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Guest Login'), findsOneWidget);
  });

  testWidgets('the concierge button opens the AI page', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthService(
        signedIn: const AppUser(uid: 'u1', email: 'guest@example.com'),
      ),
    );

    await tester.tap(find.byTooltip('Ask the concierge'));
    await tester.pumpAndSettle();

    expect(find.text('Ask the Concierge'), findsOneWidget);
  });

  test('every Firebase error code gets a friendly message', () {
    expect(authMessageForCode('invalid-email'), contains('not valid'));
    expect(authMessageForCode('weak-password'), contains('too weak'));
    expect(authMessageForCode('user-not-found'), contains('incorrect'));
    expect(authMessageForCode('wrong-password'), contains('incorrect'));
    expect(authMessageForCode('too-many-requests'), contains('Too many'));
    expect(authMessageForCode('network-request-failed'), contains('internet'));
    expect(authMessageForCode('operation-not-allowed'), contains('enabled'));
    expect(authMessageForCode('anything-else'), contains('went wrong'));
    expect(AuthException('Boom').toString(), 'Boom');
  });
}
