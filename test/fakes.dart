import 'dart:async';

import 'package:hotel_reservation_app/services/ai_service.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';
import 'package:hotel_reservation_app/services/hotel_repository.dart';
import 'package:hotel_reservation_app/services/location_service.dart';

/// In-memory auth: no Firebase, no internet. Used in tests and CI.
class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? signedIn, this.error}) : _user = signedIn {
    _controller = StreamController<AppUser?>.broadcast(
      onListen: () => _controller.add(_user),
    );
  }

  final AuthException? error;
  AppUser? _user;
  late final StreamController<AppUser?> _controller;
  final registered = <String>[];

  void _emit(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  Future<void> register(String email, String password) async {
    if (error != null) throw error!;
    registered.add(email);
    _emit(AppUser(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (error != null) throw error!;
    _emit(AppUser(uid: 'uid-$email', email: email));
  }

  @override
  Future<void> signOut() async => _emit(null);
}

/// In-memory hotels and reservations.
class FakeHotelRepository implements HotelRepository {
  FakeHotelRepository({this.failOnSave = false, this.hotels = sampleHotels});

  final bool failOnSave;
  final List<Hotel> hotels;
  final reservations = <Reservation>[];
  int seedCalls = 0;

  @override
  Stream<List<Hotel>> watchHotels() => Stream.value(hotels);

  @override
  Future<void> seedIfEmpty() async => seedCalls++;

  @override
  Future<void> addReservation(Reservation reservation) async {
    if (failOnSave) throw Exception('offline');
    reservations.add(reservation);
  }
}

class FakeAiService implements AiService {
  FakeAiService({this.answer = '', this.error});

  final String answer;
  final Object? error;
  final prompts = <String>[];

  @override
  Future<String> ask(String prompt) async {
    prompts.add(prompt);
    if (error != null) throw error!;
    return answer;
  }
}

/// A fake GPS. Defaults to standing at FCSIT.
class FakeLocationService implements LocationService {
  FakeLocationService([
    this.result = const LocationResult.ok(1.46829, 110.42905),
  ]);

  final LocationResult result;
  int calls = 0;

  @override
  Future<LocationResult> locate() async {
    calls++;
    return result;
  }
}
