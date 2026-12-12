import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/app.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:integration_test/integration_test.dart';

import '../test/fakes.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guest signs up, books a room and finds the nearest hotel', (
    tester,
  ) async {
    final hotels = FakeHotelRepository(
      hotels: const [
        Hotel(
          id: 'near',
          name: 'Near Hotel',
          address: 'Kota Samarahan',
          latitude: 1.4690,
          longitude: 110.4300,
        ),
      ],
    );
    await tester.pumpWidget(
      HotelApp(
        auth: FakeAuthService(),
        hotels: hotels,
        ai: FakeAiService(answer: 'Hello'),
        location: FakeLocationService(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Sign up.
    await tester.tap(find.text('New guest? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Email'), 'tester@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.enterText(field('Confirm password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Book a Room'), findsOneWidget);

    // Let the "Account created" message disappear.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 2. Book a room.
    await tester.tap(find.text('Select a hotel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near Hotel').last);
    await tester.pumpAndSettle();
    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.enterText(field('Phone number'), '0123456789');
    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.ensureVisible(find.text('Reserve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(hotels.reservations, hasLength(1));

    // 3. Find the nearest hotel on the map.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hotel map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Locate me'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Nearest hotel: Near Hotel'), findsOneWidget);
  });
}
