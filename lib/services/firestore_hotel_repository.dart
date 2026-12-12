import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel_repository.dart';

class FirestoreHotelRepository implements HotelRepository {
  FirestoreHotelRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _hotels =>
      _db.collection('hotels');

  CollectionReference<Map<String, dynamic>> get _reservations =>
      _db.collection('reservations');

  @override
  Stream<List<Hotel>> watchHotels() => _hotels
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Hotel.fromMap(doc.id, doc.data()))
            .toList(),
      );

  @override
  Future<void> seedIfEmpty() async {
    final existing = await _hotels.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final hotel in sampleHotels) {
      batch.set(_hotels.doc(hotel.id), hotel.toMap());
    }
    await batch.commit();
  }

  @override
  Future<void> addReservation(Reservation reservation) async {
    await _reservations.add({
      ...reservation.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
