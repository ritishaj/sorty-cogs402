import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io' show Platform;

import 'package:sorty/screens/main_navigation.dart';

class MapScreen extends StatefulWidget {
  final String? decision;
  const MapScreen({super.key, this.decision});

  @override
  MapScreenState createState() => MapScreenState();
}

class MapScreenState extends State<MapScreen> {
  static const LatLng _initialPosition = LatLng(49.2827, -123.1207);
  late GoogleMapController _mapController;
  LatLng? _userLocation;
  String? _selectedMarkerTitle;
  OverlayEntry? _overlayEntry;
  final GlobalKey _mapKey = GlobalKey();
  String? _pendingInfoWindow;
  LatLng? _pendingPosition;
  String? _lastTappedMarkerId;

  // Define location categories
  final Map<String, List<Map<String, dynamic>>> _locationCategories = {
    'Resell': [
      {
        'id': 'hunter_hare',
        'name': 'Hunter & Hare',
        'position': const LatLng(49.28100, -123.11623),
      },
      {
        'id': 'mintage_vintage',
        'name': 'Mintage Vintage',
        'position': const LatLng(49.27670, -123.12160),
      },
      {
        'id': 'front_and_company',
        'name': 'Front & Company',
        'position': const LatLng(49.25751, -123.10123),
      },
      {
        'id': 'turnabout_luxury_resale',
        'name': 'Turnabout Luxury Resale',
        'position': const LatLng(49.26821, -123.15697),
      },
      {
        'id': 'mine_and_yours',
        'name': 'Mine & Yours',
        'position': const LatLng(49.28285, -123.12489),
      },
    ],
    'Donate': [
      {
        'id': 'salvation_army',
        'name': 'Salvation Army Thrift Store',
        'position': const LatLng(49.16659, -122.84488),
      },
      {
        'id': 'value_village_vancouver',
        'name': 'Value Village Vancouver',
        'position': const LatLng(49.26821, -123.15697),
      },
      {
        'id': 'big_brothers',
        'name': 'Big Brothers Clothing Donation',
        'position': const LatLng(49.26347, -123.13813),
      },
      {
        'id': 'downtown_eastside_women',
        'name': 'Downtown Eastside Women\'s Centre',
        'position': const LatLng(49.28161, -123.09873),
      },
    ],
    'Recycle': [
      {
        'id': 'our_social_fabric',
        'name': 'Our Social Fabric',
        'position': const LatLng(49.28297, -123.10858),
      },
      {
        'id': 'fabcycle',
        'name': 'FabCycle',
        'position': const LatLng(49.28190, -123.11934),
      },
      {
        'id': 'h_and_m',
        'name': 'H&M Clothing Recycling',
        'position': const LatLng(49.28285, -123.12489),
      },
      {
        'id': 'uniqlo',
        'name': 'UNIQLO Clothing Recycling',
        'position': const LatLng(49.28346, -123.11822),
      },
    ],
  };

  // Get filtered markers based on decision
  Set<Marker> get _markers {
    if (widget.decision == null) {
      // If no decision is provided, show all markers
      return _getAllMarkers();
    }

    // Get locations for the specific decision
    final locations = _locationCategories[widget.decision] ?? [];
    return locations.map((location) {
      return Marker(
        markerId: MarkerId(location['id']),
        position: location['position'],
        infoWindow: Platform.isAndroid 
          ? InfoWindow(title: location['name']) 
          : const InfoWindow(),
        onTap: () => _handleMarkerTap(
          location['name'],
          location['position'],
          location['id'],
        ),
      );
    }).toSet();
  }

  // Get all markers
  Set<Marker> _getAllMarkers() {
    final allMarkers = <Marker>{};
    
    _locationCategories.forEach((category, locations) {
      locations.forEach((location) {
        allMarkers.add(Marker(
          markerId: MarkerId(location['id']),
          position: location['position'],
          infoWindow: Platform.isAndroid 
            ? InfoWindow(title: location['name']) 
            : const InfoWindow(),
          onTap: () => _handleMarkerTap(
            location['name'],
            location['position'],
            location['id'],
          ),
        ));
      });
    });

    return allMarkers;
  }

  void _showInfoWindow(String title, LatLng position) async {
    print('_showInfoWindow called for title: $title');
    print('Current selectedMarkerTitle: $_selectedMarkerTitle');
    print('Current overlayEntry: $_overlayEntry');
    
    _removeOverlay();
    
    // Get the render box of the map
    final RenderBox? renderBox = _mapKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    // Create a GlobalKey to measure the box size
    final GlobalKey boxKey = GlobalKey();
    
    _overlayEntry = OverlayEntry(
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final RenderBox? box = boxKey.currentContext?.findRenderObject() as RenderBox?;
          if (box != null) {
            final boxWidth = box.size.width;
            final boxHeight = box.size.height;
            print('Info window size: $boxWidth x $boxHeight');
            _overlayEntry?.markNeedsBuild();
          }
        });

        final size = MediaQuery.of(context).size;
        final RenderBox? box = boxKey.currentContext?.findRenderObject() as RenderBox?;
        final offset = box != null 
            ? Offset(-box.size.width / 2, -box.size.height / 2)
            : const Offset(0, 0);

        return Positioned(
          left: size.width / 2,
          top: size.height / 2,
          child: Transform.translate(
            offset: offset,
            child: Material(
              key: boxKey,
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 10),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() {
      _selectedMarkerTitle = title;
    });
    print('Info window shown. New selectedMarkerTitle: $_selectedMarkerTitle');
  }

  void _removeOverlay() {
    print('_removeOverlay called. Current selectedMarkerTitle: $_selectedMarkerTitle');
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      _pendingInfoWindow = null;
      _pendingPosition = null;
      setState(() {
        _selectedMarkerTitle = null;
      });
      print('Overlay removed. New selectedMarkerTitle: $_selectedMarkerTitle');
    }
  }

  void _handleMarkerTap(String title, LatLng position, String markerId) async {
    print('\n_handleMarkerTap called for: $title');
    print('Current selectedMarkerTitle: $_selectedMarkerTitle');
    print('Last tapped marker: $_lastTappedMarkerId');
    print('Current marker: $markerId');
    
    if (Platform.isIOS) {
      final currentPosition = await _mapController.getLatLng(
        ScreenCoordinate(
          x: MediaQuery.of(context).size.width ~/ 2,
          y: MediaQuery.of(context).size.height ~/ 2,
        ),
      );
      
      bool isMarkerCentered = (currentPosition.latitude - position.latitude).abs() <= 0.001 && 
                             (currentPosition.longitude - position.longitude).abs() <= 0.001;
      
      print('Is marker centered? $isMarkerCentered');
      
      if (!isMarkerCentered) {
        // If marker is not centered, always move to it
        print('Marker not centered - moving camera');
        _removeOverlay();
        _pendingInfoWindow = title;
        _pendingPosition = position;
        _mapController.animateCamera(
          CameraUpdate.newLatLng(position)
        );
      } else if (_lastTappedMarkerId == markerId && _overlayEntry == null) {
        // If marker is centered and it's the same marker being tapped again with no overlay
        print('Same centered marker tapped again - showing info window');
        _showInfoWindow(title, position);
      }
      _lastTappedMarkerId = markerId;
    } else {
      _mapController.animateCamera(
        CameraUpdate.newLatLng(position)
      );
    }
  }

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
  void dispose() {
    _removeOverlay();
    _selectedMarkerTitle = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _removeOverlay();
            if (widget.decision == null) {
              print('Navigating back to home');
              Navigator.pop(context);

            } else {
                  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    
    // Use the main navigation key to force the index to 0 (home)
    try {
      final mainNavState = MainNavigation.navigationKey.currentState;
      if (mainNavState != null) {
        // Call the public method directly
        mainNavState.updateIndex(0);
      } else {
        print('MainNavigation state is null');
      }
    } catch (e) {
      print('Could not access MainNavigation: $e');
    }
            }
          },
        ),
        title: Text(widget.decision != null 
          ? '${widget.decision} Locations' 
          : 'All Locations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _checkAndRequestPermission,
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            key: _mapKey,
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: _initialPosition,
              zoom: 12,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onTap: (_) => _removeOverlay(),
            onCameraMove: (_) => _removeOverlay(),
            onCameraIdle: () {
              if (_pendingInfoWindow != null && _pendingPosition != null) {
                _showInfoWindow(_pendingInfoWindow!, _pendingPosition!);
                _pendingInfoWindow = null;
                _pendingPosition = null;
              }
            },
          ),
        ],
      ),
    );
  }
}
