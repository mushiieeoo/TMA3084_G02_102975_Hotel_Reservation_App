/// One document in the `hotels` collection.
class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.address,
    this.latitude,
    this.longitude,
  });

  factory Hotel.fromMap(String id, Map<String, dynamic> data) => Hotel(
    id: id,
    name: data['name'] as String? ?? 'Unnamed hotel',
    address: data['address'] as String? ?? '',
    latitude: (data['latitude'] as num?)?.toDouble(),
    longitude: (data['longitude'] as num?)?.toDouble(),
  );

  final String id;
  final String name;
  final String address;

  // Filled in for Part B (GPS and Map).
  final double? latitude;
  final double? longitude;

  Map<String, dynamic> toMap() => {
    'name': name,
    'address': address,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };
}

/// One document in the `reservations` collection.
class Reservation {
  const Reservation({
    required this.userId,
    required this.userEmail,
    required this.hotelId,
    required this.hotelName,
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.room,
    required this.breakfast,
  });

  final String userId;
  final String userEmail;
  final String hotelId;
  final String hotelName;
  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final String room;
  final bool breakfast;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'userEmail': userEmail,
    'hotelId': hotelId,
    'hotelName': hotelName,
    'guestName': guestName,
    'phone': phone,
    'checkIn': checkIn,
    'guests': guests,
    'room': room,
    'breakfast': breakfast,
  };
}

/// Written to `hotels` the first time a signed-in user opens the app,
/// if the collection is still empty.
const sampleHotels = [
  Hotel(
    id: 'aba-hotel-sarawak',
    name: 'ABA Hotel Sarawak',
    address: 'Kota Samarahan, Sarawak',
  ),
  Hotel(
    id: 'my-inn-kota-samarahan',
    name: 'My Inn Hotel Kota Samarahan',
    address: 'Kota Samarahan, Sarawak',
  ),
  Hotel(
    id: 'place2stay-campus-hub',
    name: 'Place2Stay Campus Hub',
    address: 'Kota Samarahan, Sarawak',
  ),
  Hotel(
    id: 'roxy-hotel-aiman',
    name: 'Roxy Hotel Aiman',
    address: 'Kota Samarahan, Sarawak',
  ),
];

/// The booking screen depends on this contract only. The app gets
/// FirestoreHotelRepository; the tests get a fake.
abstract class HotelRepository {
  Stream<List<Hotel>> watchHotels();
  Future<void> seedIfEmpty();
  Future<void> addReservation(Reservation reservation);
}
