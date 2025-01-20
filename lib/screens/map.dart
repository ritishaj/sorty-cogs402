import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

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
      markerId: MarkerId('location2'),
      position: LatLng(49.2323, -123.0934),
      infoWindow: InfoWindow(title: 'Value Village'),
    ),
  };

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  // Function to get user's current location
  Future<void> _getUserLocation() async {
    // Check if permission is granted
    PermissionStatus status = await Permission.location.request();

    if (status.isGranted) {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
        _markers.add(
          Marker(
            markerId: const MarkerId('userLocation'),
            position: _userLocation!,
            infoWindow: const InfoWindow(title: 'Your Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          ),
        );
      });

      // Move the camera to the user's location
      _mapController.animateCamera(
        CameraUpdate.newLatLng(_userLocation!),
      );
    } else {
      // Show a dialog if permission is denied
      _showPermissionDeniedDialog();
    }
  }

  // Show a dialog if location permission is denied
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Denied"),
        content: const Text("Please enable location permissions in settings to use this feature."),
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
            onPressed: _getUserLocation,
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
        myLocationEnabled: true, // Enables blue dot for user's location
      ),
    );
  }
}
