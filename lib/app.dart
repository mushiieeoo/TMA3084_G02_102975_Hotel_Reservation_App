import 'package:flutter/material.dart';

import 'ai_concierge_page.dart';
import 'booking_form_page.dart';
import 'login_page.dart';
import 'map_page.dart';
import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'services/hotel_repository.dart';
import 'services/location_service.dart';

class HotelApp extends StatelessWidget {
  const HotelApp({
    super.key,
    required this.auth,
    required this.hotels,
    required this.ai,
    required this.location,
  });

  final AuthService auth;
  final HotelRepository hotels;
  final AiService ai;
  final LocationService location;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 255, 74, 186),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: AuthGate(auth: auth, hotels: hotels, ai: ai, location: location),
    );
  }
}

/// Shows Login when signed out and the booking form when signed in.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.hotels,
    required this.ai,
    required this.location,
  });

  final AuthService auth;
  final HotelRepository hotels;
  final AiService ai;
  final LocationService location;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<AppUser?> _users = widget.auth.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return LoginPage(auth: widget.auth);

        return BookingFormPage(
          repository: widget.hotels,
          user: user,
          actions: [
            IconButton(
              tooltip: 'Hotel map',
              icon: const Icon(Icons.map),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => MapPage(
                    repository: widget.hotels,
                    location: widget.location,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Ask the concierge',
              icon: const Icon(Icons.auto_awesome),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => AiConciergePage(service: widget.ai),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(Icons.logout),
              onPressed: widget.auth.signOut,
            ),
          ],
        );
      },
    );
  }
}
