import 'package:latlong2/latlong.dart';

import 'services/hotel_repository.dart';

class NearestHotel {
  const NearestHotel(this.hotel, this.meters);

  final Hotel hotel;
  final double meters;
}

/// Returns the closest hotel that has coordinates, or null if none do.
NearestHotel? findNearestHotel(double lat, double lng, List<Hotel> hotels) {
  final distance = Distance();
  final here = LatLng(lat, lng);
  NearestHotel? best;

  for (final hotel in hotels) {
    final hLat = hotel.latitude;
    final hLng = hotel.longitude;
    if (hLat == null || hLng == null) continue;

    final meters = distance
        .as(LengthUnit.Meter, here, LatLng(hLat, hLng))
        .toDouble();
    if (best == null || meters < best.meters) {
      best = NearestHotel(hotel, meters);
    }
  }
  return best;
}

String formatDistance(double meters) => meters < 1000
    ? '${meters.round()} m'
    : '${(meters / 1000).toStringAsFixed(1)} km';
