// Flutter's built-in accessibility checks on the main study screens:
// tap targets at least 48×48 (stricter than WCAG 2.2's 24px), every tappable
// thing has a label, every button can be pressed with a screen reader, and
// text contrast meets WCAG (4.5:1, or 3:1 when large).
// Uses Flutter's own Roboto as a stand-in font; see layout_test.dart.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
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
import 'package:sorty/screens/welcome/start.dart';

import 'helpers.dart';

Future<void> _loadFonts() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, String file) async {
    final bytes = File('$dir/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }

  const weights = {'regular': 'Regular', '500': 'Medium', '600': 'Medium', '700': 'Bold', '800': 'Bold'};
  for (final family in ['Alegreya', 'AlegreyaSans']) {
    for (final w in weights.entries) {
      await load('${family}_${w.key}', 'Roboto-${w.value}.ttf');
    }
  }
  await load('Roboto', 'Roboto-Regular.ttf');
  await load('MaterialIcons', 'MaterialIcons-Regular.otf');
}

/// Buttons a screen reader announces but can't press: a label put on a
/// tappable thing with excludeSemantics and no onTap of its own.
List<String> _buttonsWithoutTap(WidgetTester tester) {
  final missing = <String>[];
  void visit(SemanticsNode node) {
    final d = node.getSemanticsData();
    final disabled = d.flagsCollection.isEnabled.toBoolOrNull() == false;
    if (d.flagsCollection.isButton && !disabled && !d.hasAction(SemanticsAction.tap)) missing.add(d.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in RendererBinding.instance.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return missing;
}

void main() {
  setUp(noLocation);
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    await _loadFonts();
  });
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> check(WidgetTester tester, Widget screen, {Future<void> Function()? then}) async {
    phone(tester, width: 400, height: 2400);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 500));
    if (then != null) await then();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(_buttonsWithoutTap(tester), isEmpty, reason: 'buttons a screen reader can’t press');
    handle.dispose();
  }

  testWidgets('first screen', (t) => check(t, const StartScreen()));
  testWidgets('Home and tab bar', (t) => check(t, MainNavigation(key: MainNavigation.navigationKey, user: AppUser(uid: 'test', email: 'test@example.com'))));
  testWidgets('Sort', (t) => check(t, const Scaffold(body: SortClothesScreen())));
  testWidgets('result', (t) => check(t, SortResultScreen(sortData: sampleSort(), gateway: FakeGateway())));
  testWidgets('result after accepting', (t) => check(t, SortResultScreen(sortData: sampleSort(), gateway: FakeGateway()), then: () async {
        await t.tap(find.text('Go with Donate'));
        await t.pump(const Duration(milliseconds: 500));
      }));
  testWidgets('community', (t) => check(t, CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records([record('a', listed: true, claimedBy: 'me')]), posts: FakePosts(tips: [tip('a', likedBy: ['x'])]))));
  for (final name in ['Tips', 'Events']) {
    testWidgets('community $name', (t) => check(
          t,
          CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records(const []), posts: FakePosts(tips: [tip('a'), tip('b', userId: 'me', status: 'pending')])),
          then: () async {
            await t.tap(find.bySemanticsLabel(name));
            await t.pump(const Duration(milliseconds: 600));
          },
        ));
  }
  testWidgets('clear-out bag', (t) => check(t, ClearOutBagScreen(records: records([record('a')]))));
  testWidgets('impact page', (t) => check(t, const StatsScreen()));

  // The large changes: chat, inbox, public profiles, handover and changing an option.
  final sam = {'sam': const PublicProfile(uid: 'sam', name: 'Sam', about: 'Swaps on weekends.')};
  FakeChats chats({List<String> blockedBy = const []}) => FakeChats(
        chats: [Chat(id: 'me_sam', members: const ['me', 'sam'], itemTitle: 'Shoes', lastText: 'Hi!', lastFrom: 'sam', lastAt: DateTime(2026, 12, 3), blockedBy: blockedBy)],
        messages: {
          'me_sam': [ChatMessage(id: '1', from: 'sam', text: 'Hi!', at: DateTime(2026, 12, 3)), ChatMessage(id: '2', from: 'me', text: 'Hello', at: DateTime(2026, 12, 3))],
        },
      );
  testWidgets('chat', (t) => check(t, ChatScreen(me: 'me', other: 'sam', chats: chats(), profiles: FakeProfiles(sam))));
  testWidgets('chat you blocked', (t) => check(t, ChatScreen(me: 'me', other: 'sam', chats: chats(blockedBy: ['me']), profiles: FakeProfiles(sam))));
  testWidgets('inbox', (t) => check(t, InboxScreen(me: 'me', chats: chats(), profiles: FakeProfiles(sam))));
  testWidgets('public profile', (t) => check(t, PublicProfileScreen(uid: 'sam', listings: records([record('s1', listed: true, userId: 'sam')]), profiles: FakeProfiles(sam), onMessage: () {})));
  final claimed = record('c1', listed: true, claimedBy: 'sam', userId: 'me').copyWith(claimExpiresAt: DateTime.now().add(const Duration(days: 3)));
  testWidgets('item with a claim to hand over', (t) => check(t, SortDetailScreen(record: claimed, claims: FakeClaims())));
  testWidgets('item you can change', (t) => check(t, SortDetailScreen(record: record('i1', userId: 'me'))));
  testWidgets('change sheet', (t) => check(t, Scaffold(body: ChangeOptionSheet(record: record('i1', userId: 'me').copyWith(status: 'completed', completedVia: 'self-report')))));
}
