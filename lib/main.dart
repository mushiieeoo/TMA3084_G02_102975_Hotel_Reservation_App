import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/firebase_ai_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_hotel_repository.dart';
import 'services/geolocator_location_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    HotelApp(
      auth: FirebaseAuthService(),
      hotels: FirestoreHotelRepository(),
      ai: FirebaseAiService(),
      location: GeolocatorLocationService(),
    ),
  );
}
