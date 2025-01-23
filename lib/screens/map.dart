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
  Marker? _selectedMarker;
  final Map<MarkerId, Marker> _markers = {};

  void _initializeMarkers() {
    _markers.addAll({
      MarkerId('location1'): Marker(
        markerId: MarkerId('location1'),
        position: LatLng(49.2827, -123.1207),
        infoWindow: InfoWindow(title: 'Thrift Store Vancouver'),
        onTap: () => _onMarkerTapped(MarkerId('location1')),
      ),
      MarkerId('location3'): Marker(
        markerId: MarkerId('location3'),
        position: LatLng(49.16659, -122.84488),
        infoWindow: InfoWindow(title: 'Salvation Army Thrift Store'),
        onTap: () => _onMarkerTapped(MarkerId('location3')),
      ),
      MarkerId('location4'): Marker(
        markerId: MarkerId('location4'),
        position: LatLng(49.20277, -122.91092),
        infoWindow: InfoWindow(title: 'Talize Thrift Store'),
        onTap: () => _onMarkerTapped(MarkerId('location4')),
      ),
      MarkerId('location5'): Marker(
        markerId: MarkerId('location5'),
        position: LatLng(49.24881, -122.88942),
        infoWindow: InfoWindow(title: 'SPCA Thrift Store'),
        onTap: () => _onMarkerTapped(MarkerId('location5')),
      ),
      MarkerId('location6'): Marker(
        markerId: MarkerId('location6'),
        position: LatLng(49.28297, -123.10858),
        infoWindow: InfoWindow(title: 'Community Thrift & Vintage'),
        onTap: () => _onMarkerTapped(MarkerId('location6')),
      ),
      MarkerId('location7'): Marker(
        markerId: MarkerId('location7'),
        position: LatLng(49.26347, -123.13813),
        infoWindow: InfoWindow(title: 'Wildlife Thrift Store'),
        onTap: () => _onMarkerTapped(MarkerId('location7')),
      ),
      MarkerId('location8'): Marker(
        markerId: MarkerId('location8'),
        position: LatLng(49.28100, -123.11623),
        infoWindow: InfoWindow(title: 'Hunter & Hare'),
        onTap: () => _onMarkerTapped(MarkerId('location8')),
      ),
      MarkerId('location9'): Marker(
        markerId: MarkerId('location9'),
        position: LatLng(49.27670, -123.12160),
        infoWindow: InfoWindow(title: 'Mintage Vintage'),
        onTap: () => _onMarkerTapped(MarkerId('location9')),
      ),
      MarkerId('location10'): Marker(
        markerId: MarkerId('location10'),
        position: LatLng(49.28190, -123.11934),
        infoWindow: InfoWindow(title: 'F as in Frank Vintage'),
        onTap: () => _onMarkerTapped(MarkerId('location10')),
      ),
    });
  }

  void _onMarkerTapped(MarkerId markerId) {
    setState(() {
      _selectedMarker = _markers[markerId];
      _mapController.showMarkerInfoWindow(markerId);
    });
  }

  @override
  void initState() {
    super.initState();
    _initializeMarkers();
    _checkAndRequestPermission();
  }

  Future<void> _getUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
        // Add a marker for user's location
        _markers[MarkerId('userLocation')] = Marker(
          markerId: MarkerId('userLocation'),
          position: _userLocation!,
          infoWindow: InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        );
      });
      // Move camera to user's location
      _mapController.animateCamera(
        CameraUpdate.newLatLng(_userLocation!),
      );
    } catch (e) {
      print("Error getting user location: $e");
    }
  }

  Future<void> _checkAndRequestPermission() async {
    LocationPermission permission;
    bool serviceEnabled;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showLocationDisabledDialog();
        return;
      }
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showPermissionDeniedDialog();
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _showPermissionPermanentlyDeniedDialog();
        return;
      }
      await _getUserLocation();
    } catch (e) {
      print("Error checking location permission: $e");
    }
  }

  void _showLocationDisabledDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Services Disabled"),
        content: const Text("Please enable location services in your device settings."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Required"),
        content: const Text("This app needs location permission to show your position on the map."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showPermissionPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Permanently Denied"),
        content: const Text("Please enable location permission in settings."),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thrift Stores Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getUserLocation,
          ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _initialPosition,
          zoom: 12,
        ),
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
        markers: Set<Marker>.of(_markers.values),
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
      ),
    );
  }
}