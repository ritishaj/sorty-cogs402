import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/models/sort_record.dart';

/// One stop on the clear-out trip and the items to leave there.
class TripStop {
  TripStop(this.location, this.items);
  final DropOffLocation location;
  final List<SortRecord> items;
}

/// Groups the clear-out bag into one trip: each item goes to a spot that
/// takes its option (or the hub it was offered through), and stops are
/// picked nearest-first so the route stays short.
class TripService {
  TripService._();

  static List<TripStop> plan(List<SortRecord> bag, {LatLng start = vancouverCentre}) {
    final fixed = <DropOffLocation, List<SortRecord>>{};
    final byCategory = <String, List<SortRecord>>{};
    for (final r in bag) {
      final hub = handoverLocations.where((h) => h.name == r.handoverHub).firstOrNull;
      if (hub != null) {
        fixed.putIfAbsent(hub, () => []).add(r);
      } else {
        byCategory.putIfAbsent(r.finalDecision, () => []).add(r);
      }
    }

    final stops = <TripStop>[];
    var here = start;
    while (fixed.isNotEmpty || byCategory.isNotEmpty) {
      final candidates = [
        ...fixed.keys,
        ...demoLocations.where((l) => byCategory.containsKey(l.category) && !l.address.contains('rotating')),
      ];
      if (candidates.isEmpty) break;
      candidates.sort((a, b) => _km(here, a.position).compareTo(_km(here, b.position)));
      final next = candidates.first;
      final items = fixed.remove(next) ?? byCategory.remove(next.category)!;
      stops.add(TripStop(next, items));
      here = next.position;
    }
    return stops;
  }

  /// Google Maps directions through every stop, starting from the phone's location.
  static Uri directionsUrl(List<TripStop> stops) {
    String q(DropOffLocation l) => '${l.position.latitude},${l.position.longitude}';
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': q(stops.last.location),
      if (stops.length > 1) 'waypoints': stops.take(stops.length - 1).map((s) => q(s.location)).join('|'),
    });
  }

  static double _km(LatLng a, LatLng b) {
    const r = 6371.0;
    final x = (b.longitude - a.longitude) * pi / 180 * cos((a.latitude + b.latitude) * pi / 360);
    final y = (b.latitude - a.latitude) * pi / 180;
    return sqrt(x * x + y * y) * r;
  }
}
