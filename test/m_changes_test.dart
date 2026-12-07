// The 2 December medium changes: reject labels, location, keepsake, decide
// later, My closet filters, Up for grabs search and the always-on tab bar.
// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show GoogleMap, LatLng;
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/sort_result.dart';
import 'package:sorty/services/location_service.dart';
import 'package:sorty/widgets/reject_reason_sheet.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  setUp(noLocation);

  group('“Not quite right” relabels the item', () {
    for (final (instead, status) in [(null, 'rejected'), ('Resell', 'accepted'), ('Keep', 'kept'), ('Decide later', 'later')]) {
      test('${instead ?? 'no answer'} becomes $status, and the rejection is still recorded', () {
        final feedback = RejectFeedback(whatsOff: rejectReasons.first, instead: instead);
        expect(feedback.status, status);
        final map = feedback.toMap();
        expect(map['rejected'], true);
        expect(map['rejectInstead'], instead);
        expect(map['chosenDecision'], status == 'accepted' || status == 'kept' ? instead : null);
        expect(map.containsKey('decideBy'), status == 'later');
      });
    }
  });

  group('Location', () {
    const downtown = LatLng(49.2827, -123.1000);

    test('no distance without a position', () {
      expect(LocationService.away(null, downtown), isNull);
      expect(LocationService.away(downtown, downtown), '0 m away');
    });

    test('the nearest spot for an option is picked from the user’s position', () {
      expect(LocationService.nearest('Donate', const LatLng(49.2510, -123.0650))!.name, 'BC SPCA Thrift Store');
      expect(LocationService.nearest('Donate', const LatLng(49.2818, -123.1015))!.name, 'DTES Women\'s Centre');
      expect(LocationService.nearest('Keep', downtown), isNull);
    });

    flowTest('the pop-up after “Yes” shows the spot, address and distance', (tester) async {
      LocationService.current = () async => const LatLng(49.2818, -123.1015);
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: FakeGateway())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go with Donate'));
      await tester.pumpAndSettle();
      expect(find.text('Where to take it'), findsOneWidget);
      expect(find.text('302 Columbia St'), findsOneWidget);
      // On the spot card, and next to each place in the list.
      expect(find.textContaining('m away'), findsWidgets);
      expect(find.text('Get directions'), findsOneWidget);
      expect(find.byType(GoogleMap), findsOneWidget);
    });

    flowTest('another place can be picked, and it is saved for the clear-out bag', (tester) async {
      LocationService.current = () async => const LatLng(49.2818, -123.1015);
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go with Donate'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a place'), findsOneWidget);
      final other = find.text('Value Village Vancouver');
      await tester.ensureVisible(other);
      await tester.tap(other);
      await tester.pumpAndSettle();
      expect(find.text('Your pick to donate it'), findsOneWidget);
      await tester.ensureVisible(find.text('Save to my bag for later'));
      await tester.tap(find.text('Save to my bag for later'));
      await tester.pumpAndSettle();
      expect(gateway.outcomes.last.extra['plannedStop'], 'Value Village Vancouver');
    });

    flowTest('picking Resell shows what it might be worth, even when Sorty suggested something else', (tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
      await tester.pumpAndSettle();
      expect(find.textContaining('Estimated resale'), findsNothing);
      await tester.ensureVisible(find.text('Resell'));
      await tester.tap(find.text('Resell'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Estimated resale: \$'), findsOneWidget);
      expect(find.textContaining('consignment store for about \$'), findsOneWidget);
      await tester.ensureVisible(find.text('Go with Resell'));
      await tester.tap(find.text('Go with Resell'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Estimated worth: \$'), findsOneWidget);
      expect(gateway.outcomes.first.extra['resaleHigh'], isA<int>());
    });
  });

  group('Result choices', () {
    flowTest('Decide later saves a date 30 days out and no choice', (tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Decide later'));
      await tester.pumpAndSettle();
      final saved = gateway.outcomes.single;
      expect(saved.status, 'later');
      expect((saved.extra['decideBy'] as DateTime).difference(DateTime.now()).inDays, inInclusiveRange(29, 30));
      expect(saved.extra.containsKey('chosenDecision'), isFalse);
    });

    flowTest('a keepsake is saved as one, with no drop-off pop-up', (tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep'));
      await tester.pump();
      await tester.tap(find.text('It’s a keepsake'));
      await tester.pump();
      await tester.tap(find.text('I’ll keep it'));
      await tester.pumpAndSettle();
      expect(gateway.outcomes.single.status, 'kept');
      expect(gateway.outcomes.single.extra['keepsake'], true);
      expect(find.text('Where to take it'), findsNothing);
    });
  });

  flowTest('Up for grabs can be searched', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records([]), posts: FakePosts()),
    ));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Items'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Swaps').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Search swaps'), 'peacoat');
    await tester.pumpAndSettle();
    expect(find.text('Navy wool peacoat'), findsOneWidget);
    expect(find.text('Cotton band tee'), findsNothing);
  });

  flowTest('the tab bar stays on pages opened from a tab, and tabs reset when re-tapped', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MainNavigation(key: MainNavigation.navigationKey, user: AppUser(uid: 'test', email: 'test@example.com')),
    ));
    await tester.pump();
    await tester.tap(find.text('Nothing finished yet'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StatsScreen), findsOneWidget);
    final homeTab = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Home' && w.properties.button == true);
    expect(homeTab, findsOneWidget);
    await tester.tap(homeTab);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StatsScreen), findsNothing);
  });
}
