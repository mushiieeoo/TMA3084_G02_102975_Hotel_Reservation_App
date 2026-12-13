import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'nearest_hotel.dart';
import 'services/hotel_repository.dart';
import 'services/location_service.dart';

/// FCSIT, UNIMAS: where the map opens.
const fcsit = LatLng(1.46829, 110.42905);

/// From env.json on your PC, or a GitHub secret in CI. Never in the code.
const mapTilerKey = String.fromEnvironment('MAPTILER_KEY');

class MapPage extends StatefulWidget {
  const MapPage({
    super.key,
    required this.repository,
    required this.location,
    this.tileKey = mapTilerKey,
  });

  final HotelRepository repository;
  final LocationService location;
  final String tileKey;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _map = MapController();
  late final Stream<List<Hotel>> _hotelStream = widget.repository.watchHotels();
  List<Hotel> _hotels = const [];
  LatLng? _me;
  String? _message;
  bool _locating = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _zoomBy(double step) {
    _map.move(_map.camera.center, _map.camera.zoom + step);
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _message = null;
    });
    final result = await widget.location.locate();
    if (!mounted) return;

    final lat = result.latitude;
    final lng = result.longitude;
    if (result.status != LocationStatus.ok || lat == null || lng == null) {
      setState(() {
        _locating = false;
        _message = locationErrorMessage(result.status);
      });
      return;
    }

    final me = LatLng(lat, lng);
    final nearest = findNearestHotel(lat, lng, _hotels);
    setState(() {
      _locating = false;
      _me = me;
      _message = nearest == null
          ? 'No hotel locations yet. Add latitude and longitude '
                'to the hotels in Firestore.'
          : 'Nearest hotel: ${nearest.hotel.name}, '
                '${formatDistance(nearest.meters)} away';
    });
    _map.move(me, 16);
  }

  void _showHotel(Hotel hotel, LatLng point) {
    final meters = const Distance()
        .as(LengthUnit.Meter, fcsit, point)
        .toDouble();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${hotel.name} · ${hotel.address} · '
            '${formatDistance(meters)} from FCSIT',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  List<Marker> _markers() {
    final me = _me;
    return [
      Marker(
        point: fcsit,
        width: 44,
        height: 44,
        child: const Tooltip(
          message: 'FCSIT, UNIMAS',
          child: Icon(Icons.school, color: Colors.indigo, size: 36),
        ),
      ),
      for (final hotel in _hotels)
        if (hotel.latitude != null && hotel.longitude != null)
          Marker(
            point: LatLng(hotel.latitude!, hotel.longitude!),
            width: 44,
            height: 44,
            child: Tooltip(
              message: hotel.name,
              child: GestureDetector(
                onTap: () => _showHotel(
                  hotel,
                  LatLng(hotel.latitude!, hotel.longitude!),
                ),
                child: const Icon(Icons.hotel, color: Colors.red, size: 36),
              ),
            ),
          ),
      if (me != null)
        Marker(
          point: me,
          width: 36,
          height: 36,
          child: const Tooltip(
            message: 'You are here',
            child: Icon(Icons.my_location, color: Colors.blue, size: 30),
          ),
        ),
    ];
  }

  Widget _controls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IconButton.filledTonal(
          tooltip: 'Centre on FCSIT',
          onPressed: () => _map.move(fcsit, 15),
          icon: const Icon(Icons.school),
        ),
        const SizedBox(height: 8),
        IconButton.filledTonal(
          tooltip: 'Zoom in',
          onPressed: () => _zoomBy(1),
          icon: const Icon(Icons.add),
        ),
        const SizedBox(height: 8),
        IconButton.filledTonal(
          tooltip: 'Zoom out',
          onPressed: () => _zoomBy(-1),
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(height: 8),
        Tooltip(
          message: 'Find me and the nearest hotel',
          child: FilledButton.icon(
            onPressed: _locating ? null : _locate,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: const Text('Locate me'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = _message;

    return Scaffold(
      appBar: AppBar(title: const Text('Hotels Near FCSIT')),
      body: StreamBuilder<List<Hotel>>(
        stream: _hotelStream,
        builder: (context, snapshot) {
          _hotels = snapshot.data ?? const [];
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: fcsit,
                  initialZoom: 15,
                  minZoom: 10,
                  maxZoom: 19,
                ),
                children: [
                  if (widget.tileKey.isNotEmpty)
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/openstreetmap/'
                          '{z}/{x}/{y}.jpg?key={key}',
                      additionalOptions: {'key': widget.tileKey},
                      userAgentPackageName: 'com.example.hotel_reservation_app',
                    ),
                  MarkerLayer(rotate: true, markers: _markers()),
                ],
              ),
              if (widget.tileKey.isEmpty)
                const Positioned(
                  top: 12,
                  left: 12,
                  right: 80,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Map tiles are off: MAPTILER_KEY is not set. '
                        'Run with --dart-define-from-file=env.json.',
                      ),
                    ),
                  ),
                ),
              Positioned(top: 12, right: 12, child: _controls()),
              if (message != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        _me == null ? Icons.location_off : Icons.hotel,
                      ),
                      title: Text(message),
                      trailing: IconButton(
                        tooltip: 'Dismiss',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _message = null),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
