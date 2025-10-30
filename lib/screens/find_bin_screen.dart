import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:latlong2/latlong.dart' as latlng;
import 'package:permission_handler/permission_handler.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  const AppHeader({required this.title, this.onBack, super.key});
  @override
  Widget build(BuildContext context) {
    final double statusBar = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      height: statusBar + 64,
      color: Theme.of(context).colorScheme.primary,
      padding: EdgeInsets.only(top: statusBar),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: onBack ?? () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class FindBinScreen extends StatefulWidget {
  const FindBinScreen({super.key});

  @override
  State<FindBinScreen> createState() => _FindBinScreenState();
}

class _FindBinScreenState extends State<FindBinScreen> {
  int _selectedFilter = 0; // 0: Nearby, 1: Verified, 2: Indoor
  gmaps.GoogleMapController? _mapController;
  bool _locationGranted = false;
  bool _loadingPermission = true;
  String? _permissionError;

  static const gmaps.LatLng _center = gmaps.LatLng(17.385044, 78.486671); // Example: Hyderabad
  static final latlng.LatLng _centerLatLng = latlng.LatLng(17.385044, 78.486671);

  // Mock marker data for each filter
  final List<List<gmaps.LatLng>> _markerSets = [
    // Nearby
    [
      gmaps.LatLng(17.385044, 78.486671),
      gmaps.LatLng(17.387140, 78.491684),
      gmaps.LatLng(17.383333, 78.476667),
    ],
    // Verified
    [
      gmaps.LatLng(17.385044, 78.486671),
      gmaps.LatLng(17.390000, 78.480000),
      gmaps.LatLng(17.388000, 78.488000),
    ],
    // Indoor
    [
      gmaps.LatLng(17.385044, 78.486671),
      gmaps.LatLng(17.384000, 78.482000),
      gmaps.LatLng(17.386000, 78.490000),
    ],
  ];

  final List<List<latlng.LatLng>> _markerSetsLatLng = [
    [
      latlng.LatLng(17.385044, 78.486671),
      latlng.LatLng(17.387140, 78.491684),
      latlng.LatLng(17.383333, 78.476667),
    ],
    [
      latlng.LatLng(17.385044, 78.486671),
      latlng.LatLng(17.390000, 78.480000),
      latlng.LatLng(17.388000, 78.488000),
    ],
    [
      latlng.LatLng(17.385044, 78.486671),
      latlng.LatLng(17.384000, 78.482000),
      latlng.LatLng(17.386000, 78.490000),
    ],
  ];

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    setState(() {
      _loadingPermission = true;
      _permissionError = null;
    });
    try {
      final status = await Permission.location.request();
      if (status.isGranted) {
        setState(() {
          _locationGranted = true;
          _loadingPermission = false;
        });
      } else if (status.isPermanentlyDenied) {
        setState(() {
          _permissionError = 'Location permission permanently denied. Please enable it in settings.';
          _loadingPermission = false;
        });
      } else {
        setState(() {
          _permissionError = 'Location permission denied.';
          _loadingPermission = false;
        });
      }
    } catch (e) {
      setState(() {
        _permissionError = 'Error requesting location permission: $e';
        _loadingPermission = false;
      });
    }
  }

  void _onMapCreated(gmaps.GoogleMapController controller) {
    _mapController = controller;
  }

  void _goToMyLocation() {
    // For mockup, just animate to center
    _mapController?.animateCamera(
      gmaps.CameraUpdate.newLatLng(_center),
    );
  }

  void _onAddBin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add Bin feature coming soon!')),
    );
  }

  bool get _useFlutterMap => true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      body: Column(
        children: [
          AppHeader(title: 'Bin details'),
          // Filter tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFilterButton('Nearby', 0),
                const SizedBox(width: 8),
                _buildFilterButton('Verified', 1),
                const SizedBox(width: 8),
                _buildFilterButton('Indoor', 2),
              ],
            ),
          ),
          // Edge-to-edge map or permission/error message
          Expanded(
            child: _loadingPermission
                ? const Center(child: CircularProgressIndicator())
                : _permissionError != null
                    ? Center(child: Text(_permissionError!, style: const TextStyle(color: Colors.red)))
                    : _useFlutterMap ? _buildFlutterMap() : _buildGoogleMap(),
          ),
        ],
      ),
      floatingActionButton: _locationGranted
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton(
                  heroTag: 'myLocation',
                  onPressed: _goToMyLocation,
                  backgroundColor: colorScheme.primary,
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 16),
                FloatingActionButton(
                  heroTag: 'addBin',
                  onPressed: _onAddBin,
                  backgroundColor: colorScheme.primary,
                  child: const Icon(Icons.add_location_alt),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildGoogleMap() {
    return gmaps.GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: const gmaps.CameraPosition(
        target: _center,
        zoom: 14.0,
      ),
      markers: _markerSets[_selectedFilter]
          .map((latLng) => gmaps.Marker(
                markerId: gmaps.MarkerId(latLng.toString()),
                position: latLng,
                icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(gmaps.BitmapDescriptor.hueGreen),
              ))
          .toSet(),
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
    );
  }

  Widget _buildFlutterMap() {
    return fmap.FlutterMap(
      options: fmap.MapOptions(
        initialCenter: _centerLatLng,
        initialZoom: 14.0,
      ),
      children: [
        fmap.TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
        ),
        fmap.MarkerLayer(
          markers: _markerSetsLatLng[_selectedFilter]
              .map((latLng) => fmap.Marker(
                    point: latLng,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on, color: Colors.green, size: 36),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildFilterButton(String label, int index) {
    final isSelected = _selectedFilter == index;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => setState(() => _selectedFilter = index),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? const Color(0xFF4CAF50) : Colors.white,
          foregroundColor: isSelected ? Colors.white : Colors.black87,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isSelected ? const Color(0xFF4CAF50) : Colors.grey.shade300,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(label),
      ),
    );
  }
} 