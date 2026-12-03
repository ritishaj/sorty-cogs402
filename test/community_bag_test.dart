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
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/services/rewards_service.dart';

import 'helpers.dart';

final _distance = RegExp(r'\d(\.\d)? ?km');

void main() {
  setUp(noLocation);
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
      await tester.pumpWidget(MaterialApp(home: CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records(listings), posts: FakePosts())));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Items'));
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
      // Finished, so there's nothing left to cancel.
      expect(find.text('Picked up ✓'), findsOneWidget);
      expect(find.text('Cancel claim'), findsNothing);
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
    flowTest('lists the items before the plan, without a map', (tester) async {
      await tester.pumpWidget(MaterialApp(home: ClearOutBagScreen(records: records([record('a')]))));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final items = tester.getTopLeft(find.text('Your items')).dy;
      expect(items, lessThan(tester.getTopLeft(find.text('Plan your drop-off')).dy));
      expect(find.byType(GoogleMap), findsNothing);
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

  group('Community tips and events', () {
    Future<FakePosts> open(WidgetTester tester, FakePosts posts, String section) async {
      await tester.pumpWidget(MaterialApp(
        home: CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com', name: 'Sam Lee'), listings: records(const []), posts: posts),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(section));
      await tester.pumpAndSettle();
      return posts;
    }

    flowTest('Hub is the default, laid out like main: events, tips, initiatives, join banner', (tester) async {
      final soon = DateTime.now().add(const Duration(days: 3));
      await tester.pumpWidget(MaterialApp(
        home: CommunityScreen(
          user: AppUser(uid: 'me', email: 'me@example.com'),
          listings: records(const []),
          posts: FakePosts(
            tips: [tip('a', likedBy: ['x', 'y']), tip('b', text: 'Fold heavy knits.'), tip('c', text: 'Mend small holes early.'), tip('d', text: 'Air-dry wool flat.')],
            events: [CommunityEvent(id: 'e1', userId: 'someone', title: 'Repair café', description: 'Mend.', place: 'Library', startsAt: soon, status: 'approved')],
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Wanted'), findsNothing);
      for (final heading in ['Upcoming events', 'Community tips', 'Local initiatives', 'Join the movement']) {
        expect(find.text(heading), findsOneWidget, reason: heading);
      }
      expect(find.text('DreamStill Clothing Swap'), findsOneWidget);
      expect(find.text('Repair café'), findsOneWidget);
      expect(find.text('In 3 days'), findsOneWidget);
      // Three tips, then a link to the rest.
      expect(find.text('Air-dry wool flat.'), findsNothing);
      expect(find.text('See all 4 tips'), findsOneWidget);
      // Real counts, not made-up ones: 2 events, 4 tips, the sample items.
      // The banner's short labels, one line each so its three boxes match.
      final banner = find.ancestor(of: find.text('Join the movement'), matching: find.byType(Column)).first;
      for (final label in ['Events', 'Tips', 'Free items']) {
        expect(find.descendant(of: banner, matching: find.text(label)), findsOneWidget, reason: label);
      }
      for (final i in ['Textile recycling', 'Repair & mending', 'Donation drop-offs', 'Resale & consignment']) {
        expect(find.text(i), findsOneWidget, reason: i);
      }
      await tester.tap(find.text('See all 4 tips'));
      await tester.pumpAndSettle();
      expect(find.text('Air-dry wool flat.'), findsOneWidget);
    });

    flowTest('Liking a tip shows straight away and saves your like', (tester) async {
      final posts = await open(tester, FakePosts(tips: [tip('a', likedBy: ['x'])]), 'Tips');
      expect(find.bySemanticsLabel('Like this tip, 1 likes'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Like this tip, 1 likes'));
      await tester.pump();
      expect(find.bySemanticsLabel('Unlike this tip, 2 likes'), findsOneWidget);
      expect(posts.likes, ['+a']);
    });

    flowTest('pending tips can’t be liked', (tester) async {
      await open(tester, FakePosts(tips: [tip('b', userId: 'me', status: 'pending')]), 'Tips');
      expect(find.textContaining('Like this tip'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Like this tip')), findsNothing);
    });

    flowTest('Tips shows approved tips, and your own pending tip with a label and delete', (tester) async {
      final posts = await open(tester, FakePosts(tips: [tip('a'), tip('b', userId: 'me', status: 'pending', text: 'Fold heavy knits.')]), 'Tips');
      expect(find.text('Wash dark jeans inside out.'), findsOneWidget);
      expect(find.text('Fold heavy knits.'), findsOneWidget);
      expect(find.text('Waiting for review'), findsOneWidget);
      expect(find.text('Sam (you)'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete your tip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(posts.deleted, ['b']);
    });

    flowTest('Tips: empty state', (tester) async {
      await open(tester, FakePosts(), 'Tips');
      expect(find.text('No tips yet. Be the first to share one!'), findsOneWidget);
    });

    flowTest('Share a tip needs 10 characters and posts under your first name', (tester) async {
      final posts = await open(tester, FakePosts(), 'Tips');
      await tester.tap(find.text('Share a tip'));
      await tester.pumpAndSettle();
      FilledButton share() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Share'));
      expect(share().onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Too short');
      await tester.pump();
      expect(find.text('Write at least 10 characters.'), findsOneWidget);
      expect(share().onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Air-dry knitwear flat.');
      await tester.pump();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(posts.sharedTips, ['Sam: Air-dry knitwear flat.']);
      expect(find.textContaining('once it’s been checked'), findsOneWidget);
    });

    flowTest('Events lists the sample swap and posted events', (tester) async {
      final soon = DateTime.now().add(const Duration(days: 3));
      await open(
        tester,
        FakePosts(events: [
          CommunityEvent(id: 'e1', userId: 'someone', title: 'Repair café', description: 'Bring a jacket to mend.', place: 'Library', startsAt: soon, status: 'approved', link: 'https://example.com'),
          CommunityEvent(id: 'e2', userId: 'me', title: 'My swap', description: 'Small swap.', place: 'My building', startsAt: soon, status: 'pending'),
        ]),
        'Events',
      );
      expect(find.text('DreamStill Clothing Swap'), findsOneWidget);
      expect(find.text('Sample event'), findsOneWidget);
      expect(find.text('Repair café'), findsOneWidget);
      expect(find.text('Tap for details'), findsOneWidget);
      expect(find.text('Waiting for review'), findsOneWidget);
      expect(find.byTooltip('Delete your event'), findsOneWidget);
    });

    flowTest('Submit event explains what’s missing and rejects non-web links', (tester) async {
      final posts = await open(tester, FakePosts(), 'Events');
      await tester.tap(find.text('Submit event'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit for review'));
      await tester.pumpAndSettle();
      expect(find.text('Add a title, description, place, and date and time.'), findsOneWidget);
      expect(posts.submittedEvents, isEmpty);
    });

    test('links and names', () {
      expect(isWebLink('https://example.com/event'), isTrue);
      expect(isWebLink('javascript:alert(1)'), isFalse);
      expect(isWebLink('example.com'), isFalse);
      expect(authorNameFor('Sam Lee'), 'Sam');
      expect(authorNameFor(null), 'Sorty member');
      expect(authorNameFor('   '), 'Sorty member');
    });
  });
}
