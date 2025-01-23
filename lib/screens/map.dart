import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  MapScreenState createState() => MapScreenState();
}

class MapScreenState extends State<MapScreen> {
  static const LatLng _initialPosition = LatLng(49.2827, -123.1207);
  late GoogleMapController _mapController;
  LatLng? _userLocation; // Stores the user's location

  // Markers for thrift stores & user's location
  final Set<Marker> _markers = {
    const Marker(
      markerId: MarkerId('location1'),
      position: LatLng(49.2827, -123.1207),
      infoWindow: InfoWindow(title: 'Thrift Store Vancouver'),
    ),
    const Marker(
      markerId: MarkerId('location3'),
      position: LatLng(49.16659, -122.84488),
      infoWindow: InfoWindow(title: 'Salvation Army Thrift Store'),
    ),
    const Marker(
      markerId: MarkerId('location4'),
      position: LatLng(49.20277, -122.91092),
      infoWindow: InfoWindow(title: 'Talize Thrift Store'),
    ),
    const Marker(
      markerId: MarkerId('location5'),
      position: LatLng(49.24881, -122.88942),
      infoWindow: InfoWindow(title: 'SPCA Thrift Store'),
    ),
    const Marker(
      markerId: MarkerId('location6'),
      position: LatLng(49.28297, -123.10858),
      infoWindow: InfoWindow(title: 'Community Thrift & Vintage'),
    ),
    const Marker(
      markerId: MarkerId('location7'),
      position: LatLng(49.26347, -123.13813),
      infoWindow: InfoWindow(title: 'Wildlife Thrift Store'),
    ),
    const Marker(
      markerId: MarkerId('location8'),
      position: LatLng(49.28100, -123.11623),
      infoWindow: InfoWindow(title: 'Hunter & Hare'),
    ),
    const Marker(
      markerId: MarkerId('location9'),
      position: LatLng(49.27670, -123.12160),
      infoWindow: InfoWindow(title: 'Mintage Vintage'),
    ),
    const Marker(
      markerId: MarkerId('location10'),
      position: LatLng(49.28190, -123.11934),
      infoWindow: InfoWindow(title: 'F as in Frank Vintage'),
    ),
  };

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermission();
  }

  Future<void> _checkAndRequestPermission() async {
    LocationPermission permission;
    bool serviceEnabled;

    try {
      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Location services are not enabled
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Location Services Disabled"),
            content: const Text(
              "Location services are disabled. Please enable location services in your device settings to use this feature.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permissions are denied, next time you could try requesting permissions again
          _showPermissionDeniedDialog();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Permissions are permanently denied, handle appropriately
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Location Permission Permanently Denied"),
            content: const Text(
              "Location permissions are permanently denied. Please enable them in your device settings.",
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await Geolocator.openAppSettings();
                },
                child: const Text("Open Settings"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
            ],
          ),
        );
        return;
      }

      // If we get here, permissions are granted, get the location
      await _getUserLocation();
    } catch (e) {
      print("Error checking location permission: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error checking location permissions. Please try again."),
        ),
      );
    }
  }

  Future<void> _getUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
      });

      // Move the camera to the user's location
      _mapController.animateCamera(
        CameraUpdate.newLatLng(_userLocation!),
      );
    } catch (e) {
      print("Error getting location: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to get current location. Please try again."),
        ),
      );
    }
  }

  // Show a dialog if location permission is denied
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Required"),
        content: const Text(
          "This app needs location permission to show your position on the map. "
          "Please grant location permission when prompted.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // Initialize Google Maps Controller
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _checkAndRequestPermission,
          ),
        ],
      ),
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: const CameraPosition(
          target: _initialPosition,
          zoom: 12,
        ),
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: false, // Disabled since we have our own button
      ),
    );
  }
}
