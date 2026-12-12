import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';

void main() {
  test('a hotel reads back what it writes', () {
    const hotel = Hotel(
      id: 'h1',
      name: 'Test Hotel',
      address: 'Kota Samarahan',
      latitude: 1.46,
      longitude: 110.42,
    );
    final copy = Hotel.fromMap('h1', hotel.toMap());

    expect(copy.name, 'Test Hotel');
    expect(copy.address, 'Kota Samarahan');
    expect(copy.latitude, 1.46);
    expect(copy.longitude, 110.42);
  });

  test('a hotel with missing fields gets safe defaults', () {
    final hotel = Hotel.fromMap('h2', {'latitude': 1});

    expect(hotel.name, 'Unnamed hotel');
    expect(hotel.address, '');
    expect(hotel.latitude, 1.0);
    expect(hotel.longitude, isNull);
    expect(hotel.toMap().containsKey('longitude'), isFalse);
  });

  test('every sample hotel has a unique id', () {
    final ids = sampleHotels.map((h) => h.id).toSet();
    expect(ids, hasLength(sampleHotels.length));
  });
}
