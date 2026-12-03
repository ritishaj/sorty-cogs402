// Layout on a narrow (320px) phone. Flutter's own Roboto stands in for the
// app's fonts: it is a real font and a little wider than them, so if nothing
// overflows here it is unlikely to on a phone. Still check by eye.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/chat.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/screens/public_profile.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/profile_service.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/sort_clothes.dart';
import 'package:sorty/screens/sort_result.dart';
import 'package:sorty/screens/welcome/sign_in.dart';
import 'package:sorty/screens/welcome/start.dart';
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/services/sort_gateway.dart';

import 'helpers.dart';

Future<void> _loadFonts() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, String file) async {
    final bytes = File('$dir/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }

  const weights = {'regular': 'Regular', '500': 'Medium', '600': 'Medium', '700': 'Bold'};
  for (final family in ['Alegreya', 'AlegreyaSans', 'Poppins']) {
    for (final w in weights.entries) {
      await load('${family}_${w.key}', 'Roboto-${w.value}.ttf');
    }
  }
  await load('Roboto', 'Roboto-Regular.ttf');
  await load('MaterialIcons', 'MaterialIcons-Regular.otf');
}

void main() {
  setUp(noLocation);
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    await _loadFonts();
  });
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    ImagePickerPlatform.instance = FakeImagePicker();
  });

  /// Shows [screen] at 320px, scrolls to the bottom, and fails on any overflow.
  Future<void> check(WidgetTester tester, String name, Widget screen, {Future<void> Function()? then, double height = 640}) async {
    phone(tester, width: 320, height: height);
    await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, home: screen));
    await tester.pump(const Duration(milliseconds: 500));
    if (then != null) await then();
    expect(tester.takeException(), isNull, reason: '$name overflowed at the top');
    final scrollable = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    if (scrollable.evaluate().isNotEmpty) {
      for (var i = 0; i < 8; i++) {
        await tester.drag(scrollable.first, const Offset(0, -500), warnIfMissed: false);
        await tester.pump();
      }
    }
    expect(tester.takeException(), isNull, reason: '$name overflowed while scrolling');
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('first screen', (t) => check(t, 'start', const StartScreen()));
  testWidgets('first screen on a short phone', (t) => check(t, 'start-short', const StartScreen(), height: 480));
  testWidgets('sign-in', (t) => check(t, 'sign-in', const Scaffold(body: SingleChildScrollView(padding: EdgeInsets.all(24), child: SignInForm()))));

  testWidgets('Sort with damage questions open', (t) => check(t, 'sort', const Scaffold(body: SortClothesScreen()), height: 1500, then: () async {
        await tap(t, find.text('Yes, there is'));
        await tap(t, find.text('Tear'));
        await tap(t, find.text('Seam Breakage'));
      }));

  testWidgets('result', (t) => check(t, 'result', SortResultScreen(sortData: sampleSort(), gateway: FakeGateway()), height: 1500));

  testWidgets('result, accepted, with a save warning', (t) => check(
        t,
        'result-accepted',
        SortResultScreen(sortData: sampleSort(), gateway: FakeGateway(saves: [SaveResult.photosMissing])),
        height: 2600,
        then: () async {
          await tap(t, find.text('Yes, donate it'));
          await tap(t, find.text('Save to my bag for later'));
        },
      ));

  for (final (i, name) in ['home', 'sort-tab', 'closet', 'community-tab', 'profile'].indexed) {
    if (name == 'closet') continue; // waits for signed-in data
    testWidgets('tab bar and $name tab', (t) => check(
          t,
          'tab-$name',
          MainNavigation(key: MainNavigation.navigationKey, user: AppUser(uid: 'test', email: 'test@example.com')),
          then: () async {
            MainNavigation.navigationKey.currentState!.updateIndex(i);
            await t.pump(const Duration(milliseconds: 500));
          },
        ));
  }

  for (final (i, name) in ['Wanted', 'Up for grabs', 'My claims'].indexed) {
    testWidgets('community: $name', (t) => check(
          t,
          'community-$i',
          CommunityScreen(
            user: AppUser(uid: 'me', email: 'me@example.com'),
            listings: records([record('a', listed: true, itemType: 'Sweater', claimedBy: 'me'), record('b', listed: true, itemType: 'Activewear')]),
            posts: FakePosts(),
          ),
          height: 1500,
          then: () async {
            await tap(t, find.bySemanticsLabel('Items'));
            await tap(t, find.text(name).first);
          },
        ));
  }

  testWidgets('community: Hub', (t) => check(
        t,
        'community-hub',
        CommunityScreen(
          user: AppUser(uid: 'me', email: 'me@example.com', name: 'Sam'),
          listings: records([record('b', listed: true, itemType: 'Activewear')]),
          posts: FakePosts(
            tips: [tip('a', text: 'A fairly long tip about washing dark jeans inside out in cold water so they keep their colour.', likedBy: ['x']), tip('b', userId: 'me', status: 'pending')],
            events: [CommunityEvent(id: 'e', userId: 'me', title: 'Neighbourhood repair café and clothing swap', description: 'Bring things to mend.', place: 'Mount Pleasant Community Centre, 1 Kingsway', startsAt: DateTime.now().add(const Duration(days: 2)), status: 'approved')],
          ),
        ),
        height: 2400,
      ));

  for (final name in ['Tips', 'Events']) {
    testWidgets('community: $name', (t) => check(
          t,
          'community-$name',
          CommunityScreen(
            user: AppUser(uid: 'me', email: 'me@example.com', name: 'Sam'),
            listings: records(const []),
            posts: FakePosts(
              tips: [tip('a', text: 'A fairly long tip about washing dark jeans inside out in cold water so they keep their colour.'), tip('b', userId: 'me', status: 'pending')],
              events: [CommunityEvent(id: 'e', userId: 'me', title: 'Neighbourhood repair café and clothing swap', description: 'Bring things to mend.', place: 'Mount Pleasant Community Centre, 1 Kingsway', startsAt: DateTime.now().add(const Duration(days: 2)), status: 'pending', link: 'https://example.com')],
            ),
          ),
          height: 1500,
          then: () => tap(t, find.bySemanticsLabel(name)),
        ));
  }

  testWidgets('result for a Resell item with a price', (t) => check(t, 'result-resell', SortResultScreen(sortData: resellSort(), gateway: FakeGateway()), height: 1500));

  testWidgets('clear-out bag', (t) => check(t, 'bag', ClearOutBagScreen(records: records([record('a'), record('b', itemType: 'Top / T-shirt')])), height: 1500));

  testWidgets('impact page', (t) => check(t, 'impact', const StatsScreen(), height: 1500));

  // The large changes, with long names and text to push the layout.
  final longName = {'sam': const PublicProfile(uid: 'sam', name: 'Samantha-Jo Featherstonehaugh', profileType: 'Community group / shelter', about: 'We collect warm clothes for winter drives across the city every weekend.')};
  final talk = FakeChats(
    chats: [Chat(id: 'me_sam', members: const ['me', 'sam'], itemTitle: 'Kids\' clothing', lastText: 'Is it still available? I could collect it on Saturday morning.', lastFrom: 'sam', lastAt: DateTime(2026, 12, 3))],
    messages: {
      'me_sam': [
        ChatMessage(id: '1', from: 'sam', text: 'Is it still available? I could collect it on Saturday morning.', at: DateTime(2026, 12, 3)),
        ChatMessage(id: '2', from: 'me', text: 'Yes! I’ll leave it at the hub.', at: DateTime(2026, 12, 3)),
      ],
    },
  );
  testWidgets('chat', (t) => check(t, 'chat', ChatScreen(me: 'me', other: 'sam', itemTitle: 'Kids\' clothing', chats: talk, profiles: FakeProfiles(longName))));
  testWidgets('inbox', (t) => check(t, 'inbox', InboxScreen(me: 'me', chats: talk, profiles: FakeProfiles(longName))));
  testWidgets('public profile', (t) => check(t, 'public-profile',
      PublicProfileScreen(uid: 'sam', listings: records([record('s1', listed: true, userId: 'sam', itemType: 'Kids\' clothing')]), profiles: FakeProfiles(longName), onMessage: () {}),
      height: 1200));
  testWidgets('item with a claim to hand over', (t) => check(t, 'handover',
      SortDetailScreen(record: record('c1', listed: true, claimedBy: 'sam', userId: 'me').copyWith(claimExpiresAt: DateTime(2026, 12, 10)), claims: FakeClaims()),
      height: 1600));
  testWidgets('result: the five option tiles are the same height', (t) async {
    await check(t, 'result-options', SortResultScreen(sortData: sampleSort(), gateway: FakeGateway()), height: 2400, then: () async {
      final heights = {
        for (final o in ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep'])
          o: t.getSize(find.ancestor(of: find.text(o).last, matching: find.byType(AnimatedContainer)).first).height,
      };
      expect(heights.values.toSet(), hasLength(1), reason: 'tile heights differ: $heights');
    });
  });
  testWidgets('My clothes: the bag card stays pinned at the bottom while items scroll', (t) async {
    final items = [for (var i = 0; i < 12; i++) record('m$i', userId: 'me')];
    await check(t, 'my-clothes', Scaffold(body: MySortsScreen(records: records(items))), then: () async {
      final card = find.text('Your clear-out bag');
      expect(card, findsOneWidget);
      final screenBottom = t.view.physicalSize.height / t.view.devicePixelRatio;
      final before = t.getRect(card);
      // Near the bottom of the screen, below the item cards.
      expect(screenBottom - before.bottom, lessThan(80));
      await t.drag(find.byType(GridView), const Offset(0, -400));
      await t.pump();
      expect(t.getRect(card), before, reason: 'the card moved while the items scrolled');
    });
  });
  testWidgets('change sheet', (t) => check(t, 'change-sheet', Scaffold(body: ChangeOptionSheet(record: record('i1', userId: 'me').copyWith(status: 'completed', completedVia: 'self-report'))), height: 1000));
  for (final (name, claim) in [
    ('waiting', record('c1', listed: true, claimedBy: 'me', itemType: 'Kids\' clothing').copyWith(claimExpiresAt: DateTime(2027, 1, 1))),
    ('ready', record('c2', listed: true, claimedBy: 'me', itemType: 'Kids\' clothing').copyWith(claimExpiresAt: DateTime(2027, 1, 1), claimDroppedOffAt: DateTime(2026, 12, 3))),
  ]) {
    testWidgets('My claims: $name', (t) => check(t, 'claims-$name',
        CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records([claim]), posts: FakePosts(), claims: FakeClaims(), chats: FakeChats(), profiles: FakeProfiles(longName)),
        height: 1400, then: () async {
          await tap(t, find.bySemanticsLabel('Items'));
          await tap(t, find.text('My claims').first);
        }));
  }
  testWidgets('Up for grabs with a lister and Message', (t) => check(t, 'grabs-lister',
      CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records([record('s1', listed: true, userId: 'sam')]), posts: FakePosts(), chats: FakeChats(), profiles: FakeProfiles(longName)),
      height: 1400, then: () async {
        await tap(t, find.bySemanticsLabel('Items'));
        await tap(t, find.text('Up for grabs').first);
      }));
}
