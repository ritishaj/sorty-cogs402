import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/trip_service.dart';

SortRecord item(String id, String decision, {String status = 'accepted', String? hub, String? stop, String? type = 'Top / T-shirt'}) => SortRecord(
      id: id,
      userId: 'u',
      recommendation: decision,
      status: status,
      conditionScore: 3,
      itemType: type,
      handoverHub: hub,
      plannedStop: stop,
    );

void main() {
  group('clear-out bag trip', () {
    test('a drop-off spot the participant picked is kept, with the rest of that option', () {
      final spots = demoLocations.where((l) => l.category == 'Donate' && !l.address.contains('rotating')).toList();
      final picked = spots.last;
      final stops = TripService.plan([item('a', 'Donate', stop: picked.name), item('b', 'Donate')]);
      expect(stops, hasLength(1));
      expect(stops.single.location, picked);
      expect(stops.single.items.map((r) => r.id), unorderedEquals(['a', 'b']));
      expect(TripService.alternatives(stops.single), containsAll(spots));
    });

    test('one stop per option, items grouped together', () {
      final stops = TripService.plan([item('a', 'Donate'), item('b', 'Donate'), item('c', 'Recycle')]);
      expect(stops.length, 2);
      expect(stops.expand((s) => s.items).map((r) => r.id).toSet(), {'a', 'b', 'c'});
      final donate = stops.firstWhere((s) => s.location.category == 'Donate');
      expect(donate.items.length, 2);
    });

    test('offered items go to the hub they were offered through', () {
      final hub = demoHubLocations.first.name;
      final stops = TripService.plan([item('a', 'Donate', hub: hub)]);
      expect(stops.single.location.name, hub);
    });

    test('kept items never go in the bag', () {
      expect(item('k', 'Keep', status: 'kept').inBag, isFalse);
      expect(item('d', 'Donate').inBag, isTrue);
    });

    test('directions link visits every stop', () {
      final stops = TripService.plan([item('a', 'Donate'), item('c', 'Recycle'), item('r', 'Repair')]);
      final url = TripService.directionsUrl(stops);
      expect(url.queryParameters['waypoints']!.split('|').length, stops.length - 1);
    });
  });

  group('QR check-in', () {
    final fab = demoLocations.firstWhere((l) => l.name == 'FabCycle');
    test('scanned code and typed short code both match', () {
      expect(checkInCode(fab), 'sorty-checkin:fabcycle');
      expect(matchesCheckIn(fab, 'sorty-checkin:fabcycle'), isTrue);
      expect(matchesCheckIn(fab, ' FabCycle '), isTrue);
    });
    test('the generic code checks in at every stop', () {
      for (final l in [...demoLocations, ...demoHubLocations]) {
        expect(matchesCheckIn(l, genericCheckInCode), isTrue, reason: l.name);
        expect(matchesCheckIn(l, ' Sorty '), isTrue, reason: l.name);
        expect(checkInShortCode(l), isNot(genericCheckInShortCode));
      }
    });
    test('another location\'s code does not match', () {
      final other = demoLocations.firstWhere((l) => l.name != 'FabCycle');
      expect(matchesCheckIn(fab, checkInCode(other)), isFalse);
      // Every stop has its own one-word code.
      final all = [...demoLocations, ...demoHubLocations].map(checkInShortCode).toList();
      expect(all.toSet().length, all.length);
      expect(all.every((c) => RegExp(r'^[a-z]+$').hasMatch(c)), isTrue);
    });
  });

  group('nudge, event and impact', () {
    test('nudge follows the season', () {
      expect(seasonalNudge(DateTime(2027, 4, 1)).title, 'Spring’s here!');
      expect(seasonalNudge(DateTime(2026, 8, 20)).season, 'moving');
    });
    test('swap event is on a Saturday at least two days away', () {
      final now = DateTime(2026, 10, 29);
      final e = upcomingSwapEvent(now);
      expect(e.start.weekday, DateTime.saturday);
      expect(e.start.difference(now).inDays, greaterThanOrEqualTo(2));
    });
    test('hangers count finished clothes, not shoes or accessories', () {
      final records = [
        item('a', 'Donate', status: 'completed'),
        item('b', 'Donate', status: 'completed', type: 'Shoes'),
        item('c', 'Donate'),
      ];
      expect(ImpactService.hangersFreed(records), 1);
    });
    test('calendar link carries the event', () {
      final url = googleCalendarUrl(title: 'Swap', start: DateTime.utc(2026, 11, 7, 19), end: DateTime.utc(2026, 11, 7, 23));
      expect(url.queryParameters['dates'], '20261107T190000Z/20261107T230000Z');
    });
  });

}
