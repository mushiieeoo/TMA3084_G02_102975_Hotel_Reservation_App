import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

import 'fakes.dart';

const testUser = AppUser(uid: 'guest-1', email: 'guest@example.com');

Future<FakeHotelRepository> pumpForm(
  WidgetTester tester, {
  FakeHotelRepository? repository,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final repo = repository ?? FakeHotelRepository();
  await tester.pumpWidget(
    MaterialApp(
      home: BookingFormPage(repository: repo, user: testUser),
    ),
  );
  await tester.pump();
  return repo;
}

Future<void> fillValidBooking(WidgetTester tester) async {
  await tester.tap(find.text('Select a hotel'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('My Inn Hotel Kota Samarahan').last);
  await tester.pumpAndSettle();

  await tester.enterText(field('Guest name'), 'Ali Hassan');
  await tester.enterText(field('Phone number'), '0123456789');

  await tester.tap(find.text('Choose check-in date'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('AC1: empty form shows an error for every required field', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Choose a hotel'), findsOneWidget);
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('AC2: phone number with fewer than 10 digits is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Phone number'), '12345');
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  testWidgets('AC3: name shorter than 3 characters is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Guest name'), 'Al');
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('AC4: valid booking opens the Choose Your Room screen', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillValidBooking(tester);

    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('AC5: typing a valid name removes the name error', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Reserve'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);

    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.pump();

    expect(find.text('Please enter your name'), findsNothing);
  });

  testWidgets('AC6: a valid booking is saved to reservations', (tester) async {
    final repo = await pumpForm(tester);
    await fillValidBooking(tester);

    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(repo.seedCalls, 1);
    expect(repo.reservations, hasLength(1));
    final saved = repo.reservations.single;
    expect(saved.userId, 'guest-1');
    expect(saved.userEmail, 'guest@example.com');
    expect(saved.hotelId, 'my-inn-kota-samarahan');
    expect(saved.hotelName, 'My Inn Hotel Kota Samarahan');
    expect(saved.guestName, 'Ali Hassan');
    expect(saved.guests, 2);
    expect(saved.room, 'double');
    expect(saved.toMap()['breakfast'], isFalse);
  });

  testWidgets('AC7: a failed save shows a message and stays on the form', (
    tester,
  ) async {
    await pumpForm(tester, repository: FakeHotelRepository(failOnSave: true));
    await fillValidBooking(tester);

    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the booking. Try again.'), findsOneWidget);
    expect(find.text('Choose Your Room'), findsNothing);
  });
}
