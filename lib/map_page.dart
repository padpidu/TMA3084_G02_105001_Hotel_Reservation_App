import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _mapController;

  bool _locationPermissionGranted = false;
  bool _isLocating = false;

  static const LatLng _fcsitLocation = LatLng(1.4635, 110.4285);

  final Set<Marker> _markers = {};

  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      _showMessage('Please enable location services.');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      _showMessage('Location permission denied.');
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      _showMessage(
        'Location permission permanently denied. '
        'Enable it in app settings.',
      );
      return false;
    }

    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _locateMe() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    try {
      final hasPermission = await _checkLocationPermission();

      if (!hasPermission) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _locationPermissionGranted = true;
      });

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          16,
        ),
      );
    } catch (e) {
      _showMessage('Unable to get your location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<void> _findNearestHotel(List<Map<String, dynamic>> hotels) async {
    try {
      final hasPermission = await _checkLocationPermission();

      if (!hasPermission) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (hotels.isEmpty) {
        _showMessage('No hotels available.');
        return;
      }

      Map<String, dynamic>? nearestHotel;
      double shortestDistance = double.infinity;

      for (final hotel in hotels) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          (hotel['latitude'] as num).toDouble(),
          (hotel['longitude'] as num).toDouble(),
        );

        if (distance < shortestDistance) {
          shortestDistance = distance;
          nearestHotel = hotel;
        }
      }

      if (!mounted || nearestHotel == null) return;

      setState(() {
        _locationPermissionGranted = true;
      });

      final destination = LatLng(
        (nearestHotel['latitude'] as num).toDouble(),
        (nearestHotel['longitude'] as num).toDouble(),
      );

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(destination, 16),
      );

      _showMessage(
        'Nearest hotel: ${nearestHotel['name']} '
        '(${(shortestDistance / 1000).toStringAsFixed(2)} km)',
      );
    } catch (e) {
      _showMessage('Unable to find nearest hotel: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Locations'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load hotel locations.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final hotels = snapshot.data!.docs
              .where(
                (doc) =>
                    doc.data()['latitude'] is num &&
                    doc.data()['longitude'] is num,
              )
              .map((doc) {
                return {...doc.data(), 'id': doc.id};
              })
              .toList();

          _markers
            ..clear()
            ..add(
              Marker(
                markerId: const MarkerId('fcsit'),
                position: _fcsitLocation,
                infoWindow: InfoWindow(
                  title: 'FCSIT, UNIMAS',
                  snippet: 'Faculty of Computer Science',
                ),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueAzure,
                ),
              ),
            );

          for (final hotel in hotels) {
            _markers.add(
              Marker(
                markerId: MarkerId(hotel['id']),
                position: LatLng(
                  (hotel['latitude'] as num).toDouble(),
                  (hotel['longitude'] as num).toDouble(),
                ),
                infoWindow: InfoWindow(
                  title: hotel['name']?.toString() ?? 'Hotel',
                  snippet: 'RM ${hotel['pricePerNight'] ?? 0} per night',
                ),
              ),
            );
          }

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: _fcsitLocation,
                  zoom: 15,
                ),
                markers: _markers,
                myLocationEnabled: _locationPermissionGranted,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                onMapCreated: (controller) {
                  _mapController = controller;
                },
              ),
              Positioned(
                right: 16,
                bottom: 24,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'locateMe',
                      tooltip: 'Locate Me',
                      onPressed: _locateMe,
                      child: _isLocating
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.my_location),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.small(
                      heroTag: 'nearestHotel',
                      tooltip: 'Find Nearest Hotel',
                      onPressed: () => _findNearestHotel(hotels),
                      child: const Icon(Icons.near_me),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
