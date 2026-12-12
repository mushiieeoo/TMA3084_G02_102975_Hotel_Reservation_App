import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult.failed(LocationStatus.serviceOff);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult.failed(LocationStatus.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult.failed(LocationStatus.deniedForever);
    }

    final position = await Geolocator.getCurrentPosition();
    return LocationResult.ok(position.latitude, position.longitude);
  }
}
