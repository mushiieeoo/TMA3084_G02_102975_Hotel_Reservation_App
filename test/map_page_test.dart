import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/map_page.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:hotel_reservation_app/services/location_service.dart';

import 'fakes.dart';

const testHotels = [
  Hotel(
    id: 'near',
    name: 'Near Hotel',
    address: 'Samarahan',
    latitude: 1.4690,
    longitude: 110.4300,
  ),
  Hotel(
    id: 'far',
    name: 'Far Hotel',
    address: 'Kuching',
    latitude: 1.4700,
    longitude: 110.4250,
  ),
  Hotel(id: 'none', name: 'No Coordinates Hotel', address: 'Unknown'),
];

Future<void> pumpMap(
  WidgetTester tester, {
  LocationResult result = const LocationResult.ok(1.46829, 110.42905),
  List<Hotel> hotels = testHotels,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MapPage(
        repository: FakeHotelRepository(hotels: hotels),
        location: FakeLocationService(result),
      ),
    ),
  );
  await tester.pump();
}

Future<void> tapLocate(WidgetTester tester) async {
  await tester.tap(find.text('Locate me'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('B1: the map opens with the FCSIT marker', (tester) async {
    await pumpMap(tester);

    expect(find.text('Hotels Near FCSIT'), findsOneWidget);
    expect(find.byTooltip('FCSIT, UNIMAS'), findsOneWidget);
  });

  testWidgets('B1: the map buttons have tooltips and work', (tester) async {
    await pumpMap(tester);

    for (final tip in ['Centre on FCSIT', 'Zoom in', 'Zoom out']) {
      expect(find.byTooltip(tip), findsOneWidget);
      await tester.tap(find.byTooltip(tip));
      await tester.pump();
    }
    expect(find.byTooltip('Find me and the nearest hotel'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a key the map explains how to add one', (tester) async {
    await pumpMap(tester);
    expect(find.textContaining('MAPTILER_KEY is not set'), findsOneWidget);
  });

  testWidgets('B2: only hotels with coordinates get markers', (tester) async {
    await pumpMap(tester);

    expect(find.byTooltip('Near Hotel'), findsOneWidget);
    expect(find.byTooltip('Far Hotel'), findsOneWidget);
    expect(find.byTooltip('No Coordinates Hotel'), findsNothing);
  });

  testWidgets('B2: tapping a hotel marker shows its details and distance', (
    tester,
  ) async {
    await pumpMap(tester);

    await tester.tap(find.byTooltip('Near Hotel'));
    await tester.pump();

    expect(
      find.text('Near Hotel · Samarahan · 132 m from FCSIT'),
      findsOneWidget,
    );
  });

  testWidgets('B3: locate me shows the nearest hotel', (tester) async {
    await pumpMap(tester);
    await tapLocate(tester);

    expect(find.textContaining('Nearest hotel: Near Hotel'), findsOneWidget);
    expect(find.byTooltip('You are here'), findsOneWidget);
  });

  testWidgets('B3: the message can be dismissed', (tester) async {
    await pumpMap(tester);
    await tapLocate(tester);

    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pump();

    expect(find.textContaining('Nearest hotel'), findsNothing);
  });

  testWidgets('B3: no hotel coordinates gives a clear message', (tester) async {
    await pumpMap(tester, hotels: sampleHotels);
    await tapLocate(tester);

    expect(find.textContaining('No hotel locations yet'), findsOneWidget);
  });

  testWidgets('B4: denied permission shows a message', (tester) async {
    await pumpMap(
      tester,
      result: const LocationResult.failed(LocationStatus.denied),
    );
    await tapLocate(tester);

    expect(find.textContaining('permission was denied'), findsOneWidget);
    expect(find.byTooltip('You are here'), findsNothing);
  });

  testWidgets('B4: permanently denied permission shows a message', (
    tester,
  ) async {
    await pumpMap(
      tester,
      result: const LocationResult.failed(LocationStatus.deniedForever),
    );
    await tapLocate(tester);

    expect(find.textContaining('permanently denied'), findsOneWidget);
  });

  testWidgets('B4: location turned off shows a message', (tester) async {
    await pumpMap(
      tester,
      result: const LocationResult.failed(LocationStatus.serviceOff),
    );
    await tapLocate(tester);

    expect(find.textContaining('Location is turned off'), findsOneWidget);
  });
}
