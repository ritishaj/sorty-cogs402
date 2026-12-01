// Community tabs, the Up for grabs board and the clear-out bag, using made-up
// items. Nothing reaches the live project.
// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/services/rewards_service.dart';

import 'helpers.dart';

final _distance = RegExp(r'\d(\.\d)? ?km');

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Community', () {
    final listings = [
      record('open', listed: true, itemType: 'Activewear'),
      record('done', listed: true, status: 'completed', itemType: 'Dress / Skirt'),
      record('mine-done', listed: true, status: 'completed', claimedBy: 'me', itemType: 'Accessory'),
    ];

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records(listings))));
      await tester.pumpAndSettle();
    }

    flowTest('each tab has its own one-line explanation', (tester) async {
      await open(tester);
      for (final (i, name) in ['Wanted', 'Up for grabs', 'My claims'].indexed) {
        await tester.tap(find.text(name).first);
        await tester.pumpAndSettle();
        expect(find.text(communityTabHelp[i]), findsOneWidget, reason: name);
      }
    });

    flowTest('no tab shows a distance or says anything is “nearby”', (tester) async {
      await open(tester);
      for (final name in ['Wanted', 'Up for grabs', 'My claims']) {
        await tester.tap(find.text(name).first);
        await tester.pumpAndSettle();
        final text = screenText(tester);
        expect(text, isNot(matches(_distance)), reason: name);
        expect(text.toLowerCase(), isNot(contains('nearby')), reason: name);
      }
    });

    flowTest('finished items leave Up for grabs', (tester) async {
      await open(tester);
      await tester.tap(find.text('Up for grabs').first);
      await tester.pumpAndSettle();
      expect(find.text('Activewear'), findsWidgets);
      expect(find.text('Dress / Skirt'), findsNothing);
      expect(find.text('Accessory'), findsNothing);
    });

    flowTest('but a finished item you claimed stays in My claims', (tester) async {
      await open(tester);
      await tester.tap(find.text('My claims').first);
      await tester.pumpAndSettle();
      expect(find.text('Accessory'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    test('match labels count organisations without claiming they are close', () {
      expect(wantedLabel(1), '1 sample organization wants this type of item');
      expect(wantedLabel(2), '2 sample organizations want this type of item');
    });

    test('item-type matching itself is unchanged', () {
      expect(matchWishlists('Top / T-shirt', 'Recycle').map((w) => w.who), ['FabCycle']);
      expect(matchWishlists('Pants / Jeans', 'Donate').map((w) => w.who), ['Riley Park Sewing Collective']);
      expect(matchWishlists(null, 'Donate'), isEmpty);
    });
  });

  group('Clear-out bag', () {
    flowTest('lists the stops and items above the map, with points help and the same actions', (tester) async {
      await tester.pumpWidget(MaterialApp(home: ClearOutBagScreen(records: records([record('a')]))));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final stops = tester.getTopLeft(find.text('Your stops')).dy;
      expect(stops, lessThan(tester.getTopLeft(find.byType(GoogleMap)).dy));
      expect(find.text(RewardsService.pointsHelp), findsOneWidget);
      expect(find.text('Check in with QR'), findsOneWidget);
      expect(find.text('Done, no code (no points)'), findsOneWidget);
      expect(find.text('Open the trip in Google Maps'), findsOneWidget);
      expect(find.text('Pick a day'), findsOneWidget);
    });

    test('calendar title handles one item and several', () {
      expect(dropOffTitle(1), 'Sorty drop-off: 1 item');
      expect(dropOffTitle(3), 'Sorty drop-off: 3 items');
    });
  });
}
