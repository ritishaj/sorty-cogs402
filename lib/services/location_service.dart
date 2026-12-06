import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sorty/data/demo_locations.dart';

/// Where the user is, and how far things are from there. Without permission or
/// a fix, everything still works; distances are just not shown.
class LocationService {
  LocationService._();

  /// Tests replace this with a fixed answer.
  static Future<LatLng?> Function() current = _fromDevice;

  static Future<LatLng?> _fromDevice() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 10)),
      );
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }

  static double km(LatLng a, LatLng b) {
    const r = 6371.0;
    final x = (b.longitude - a.longitude) * pi / 180 * cos((a.latitude + b.latitude) * pi / 360);
    final y = (b.latitude - a.latitude) * pi / 180;
    return sqrt(x * x + y * y) * r;
  }

  /// Straight-line distance, e.g. "850 m away" or "2.3 km away". Null when the
  /// user's position isn't known.
  static String? away(LatLng? from, LatLng to) {
    if (from == null) return null;
    final d = km(from, to);
    return d < 1 ? '${(d * 100).round() * 10} m away' : '${d.toStringAsFixed(d < 10 ? 1 : 0)} km away';
  }

  /// The closest spot for an option, or the first listed one if the position
  /// isn't known. Null for options with no drop-off (such as Keep).
  static DropOffLocation? nearest(String category, LatLng? from) => spotsFor(category, from).firstOrNull;

  /// Every spot for an option, nearest first when the position is known.
  static List<DropOffLocation> spotsFor(String category, LatLng? from) {
    final spots = demoLocations.where((l) => l.category == category && !l.address.contains('rotating')).toList();
    if (from != null) spots.sort((a, b) => km(from, a.position).compareTo(km(from, b.position)));
    return spots;
  }
}
