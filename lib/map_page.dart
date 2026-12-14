import 'package:material_ui/material_ui.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  late final MapController _map;

  String _locationMessage = 'Hotel locations around FCSIT';

  @override
  void initState() {
    super.initState();
    _map = MapController();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<Position?> _getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition();
  }

  Future<void> _locateMe(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> hotels,
  ) async {
    final permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationMessage = 'Location permission permanently denied.';
      });
      return;
    }

    final position = await _getPosition();

    if (!mounted) return;

    if (position == null) {
      setState(() {
        _locationMessage =
            'Location unavailable. Please enable GPS and allow permission.';
      });
      return;
    }

    final userLocation = LatLng(position.latitude, position.longitude);

    _map.move(userLocation, 16);

    if (hotels.isEmpty) {
      setState(() {
        _locationMessage = 'Your current location has been found.';
      });
      return;
    }

    String nearestHotel = '';
    double shortestDistance = double.infinity;

    for (final hotel in hotels) {
      final data = hotel.data();
      final lat = (data['latitude'] as num?)?.toDouble();
      final lng = (data['longitude'] as num?)?.toDouble();

      if (lat == null || lng == null) continue;

      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        lat,
        lng,
      );

      if (distance < shortestDistance) {
        shortestDistance = distance;
        nearestHotel = data['name']?.toString() ?? 'Hotel';
      }
    }

    setState(() {
      _locationMessage = nearestHotel.isEmpty
          ? 'No hotel coordinates found in Firestore.'
          : 'Nearest hotel: $nearestHotel '
                '(${(shortestDistance / 1000).toStringAsFixed(2)} km away)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Location')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          final hotels = snapshot.data?.docs ?? [];

          final markers = <Marker>[
            for (final hotel in hotels)
              if (hotel.data()['latitude'] is num &&
                  hotel.data()['longitude'] is num)
                Marker(
                  point: LatLng(
                    (hotel.data()['latitude'] as num).toDouble(),
                    (hotel.data()['longitude'] as num).toDouble(),
                  ),
                  child: Tooltip(
                    message: hotel.data()['name']?.toString() ?? 'Hotel',
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ),
          ];

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: const LatLng(1.46829, 110.42905),
                  initialZoom: 15,
                  minZoom: 5,
                  maxZoom: 20,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                        '?key=$mapTilerKey',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tooltip(
                        message: 'Move to Summer Mall',
                        child: ElevatedButton(
                          onPressed: () {
                            _map.move(
                              const LatLng(1.45502, 110.45881),
                              _map.camera.zoom,
                            );
                          },
                          child: const Text('Go to Summer Mall'),
                        ),
                      ),
                      Tooltip(
                        message: 'Zoom in on the map',
                        child: ElevatedButton(
                          onPressed: () {
                            _map.move(_map.camera.center, _map.camera.zoom + 1);
                          },
                          child: const Text('Zoom in'),
                        ),
                      ),
                      Tooltip(
                        message: 'Rotate map by 45 degrees',
                        child: ElevatedButton(
                          onPressed: () {
                            _map.rotate(_map.camera.rotation + 45);
                          },
                          child: const Text('Rotate 45°'),
                        ),
                      ),
                      Tooltip(
                        message: 'Find Vivacity Megamall',
                        child: ElevatedButton(
                          onPressed: () async {
                            final geo = await FmService().getGeocode(
                              address: 'Vivacity Megamall, Kuching',
                            );

                            if (!mounted ||
                                geo?.lat == null ||
                                geo?.lng == null) {
                              return;
                            }

                            _map.move(
                              LatLng(geo!.lat, geo.lng),
                              _map.camera.zoom,
                            );
                          },
                          child: const Text('Go to Vivacity'),
                        ),
                      ),
                      Tooltip(
                        message: 'Find your current location and nearest hotel',
                        child: ElevatedButton(
                          onPressed: snapshot.hasData
                              ? () => _locateMe(hotels)
                              : null,
                          child: const Text('Locate me'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(_locationMessage),
                        ),
                      ),
                      if (snapshot.hasError)
                        const Text('Unable to load hotel locations.'),
                    ],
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
