import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/nearest_hotel.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:hotel_reservation_app/services/location_service.dart';

const a = Hotel(
  id: 'a',
  name: 'A',
  address: '',
  latitude: 1.4690,
  longitude: 110.4300,
);
const b = Hotel(
  id: 'b',
  name: 'B',
  address: '',
  latitude: 1.5500,
  longitude: 110.3500,
);
const noCoords = Hotel(id: 'c', name: 'C', address: '');

void main() {
  test('picks the closest hotel', () {
    final result = findNearestHotel(1.46829, 110.42905, [b, a]);
    expect(result?.hotel.id, 'a');
    expect(result!.meters, lessThan(500));
  });

  test('skips hotels without coordinates', () {
    final result = findNearestHotel(1.46829, 110.42905, [noCoords, b]);
    expect(result?.hotel.id, 'b');
  });

  test('returns null when no hotel has coordinates', () {
    expect(findNearestHotel(1.46829, 110.42905, [noCoords]), isNull);
    expect(findNearestHotel(1.46829, 110.42905, []), isNull);
  });

  test('formats metres and kilometres', () {
    expect(formatDistance(250.4), '250 m');
    expect(formatDistance(1234), '1.2 km');
  });

  test('every failed status has a message', () {
    for (final s in [
      LocationStatus.serviceOff,
      LocationStatus.denied,
      LocationStatus.deniedForever,
    ]) {
      expect(locationErrorMessage(s), isNotEmpty);
    }
    expect(locationErrorMessage(LocationStatus.ok), isEmpty);
  });

  test('a failed result has no coordinates', () {
    const r = LocationResult.failed(LocationStatus.denied);
    expect(r.latitude, isNull);
    expect(r.longitude, isNull);
  });
}
