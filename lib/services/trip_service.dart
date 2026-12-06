import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/location_service.dart';

/// One stop on the clear-out trip and the items to leave there.
class TripStop {
  TripStop(this.location, this.items);
  final DropOffLocation location;
  final List<SortRecord> items;
}

/// Groups the clear-out bag into one trip: each item goes to a spot that
/// takes its option (or the hub it was offered through), and stops are
/// picked nearest-first so the route stays short. A spot the participant
/// picked for an item (its planned stop) is kept.
class TripService {
  TripService._();

  static List<TripStop> plan(List<SortRecord> bag, {LatLng start = vancouverCentre}) {
    final fixed = <DropOffLocation, List<SortRecord>>{};
    final byCategory = <String, List<SortRecord>>{};
    for (final r in bag) {
      final hub = handoverLocations.where((h) => h.name == r.handoverHub).firstOrNull ??
          demoLocations.where((l) => l.name == r.plannedStop && l.category == r.finalDecision).firstOrNull;
      if (hub != null) {
        fixed.putIfAbsent(hub, () => []).add(r);
      } else {
        byCategory.putIfAbsent(r.finalDecision, () => []).add(r);
      }
    }

    final stops = <TripStop>[];
    var here = start;
    while (fixed.isNotEmpty || byCategory.isNotEmpty) {
      // Options with a spot the participant picked go there, not to the nearest.
      final picked = fixed.keys.where(demoLocations.contains).map((l) => l.category).toSet();
      final candidates = [
        ...fixed.keys,
        ...demoLocations.where((l) =>
            byCategory.containsKey(l.category) && !picked.contains(l.category) && !l.address.contains('rotating')),
      ];
      if (candidates.isEmpty) break;
      candidates.sort((a, b) => LocationService.km(here, a.position).compareTo(LocationService.km(here, b.position)));
      final next = candidates.first;
      final items = [
        ...?fixed.remove(next),
        // Unpicked items of the same option join a stop the participant chose.
        if (demoLocations.contains(next)) ...?byCategory.remove(next.category),
      ];
      stops.add(TripStop(next, items));
      here = next.position;
    }
    return stops;
  }

  /// Other spots that take the same option as [stop], nearest first.
  static List<DropOffLocation> alternatives(TripStop stop, {LatLng? from}) {
    final spots = demoLocations
        .where((l) => l.category == stop.location.category && !l.address.contains('rotating'))
        .toList();
    if (from != null) spots.sort((a, b) => LocationService.km(from, a.position).compareTo(LocationService.km(from, b.position)));
    return spots;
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
}
