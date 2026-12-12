enum LocationStatus { ok, serviceOff, denied, deniedForever }

/// The result of asking for the user's position, without plugin types.
class LocationResult {
  const LocationResult.ok(this.latitude, this.longitude)
    : status = LocationStatus.ok;

  const LocationResult.failed(this.status) : latitude = null, longitude = null;

  final LocationStatus status;
  final double? latitude;
  final double? longitude;
}

/// The map depends on this only. The app gets GeolocatorLocationService;
/// the tests get a fake.
abstract class LocationService {
  Future<LocationResult> locate();
}

/// The message shown on the map when the position is not available.
String locationErrorMessage(LocationStatus status) => switch (status) {
  LocationStatus.serviceOff =>
    'Location is turned off. Turn it on in your phone settings, '
        'then tap Locate me again.',
  LocationStatus.denied =>
    'Location permission was denied, so the nearest hotel cannot be found. '
        'You can still browse the hotels on the map.',
  LocationStatus.deniedForever =>
    'Location permission is permanently denied. Allow it in '
        'Settings > Apps > Permissions, then try again.',
  LocationStatus.ok => '',
};
