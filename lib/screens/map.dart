import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  MapScreenState createState() => MapScreenState();
}

class MapScreenState extends State<MapScreen> {
  // Initial position of the map (centered on Vancouver for example)
  static const LatLng _initialPosition = LatLng(49.2827, -123.1207);

  // Google Map Controller
  late GoogleMapController _mapController;

  // List of markers to display
  // update these based on client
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

  // Function to initialize the map controller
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
      ),
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: const CameraPosition(
          target: _initialPosition,
          zoom: 12,
        ),
        markers: _markers,
      ),
    );
  }
}
