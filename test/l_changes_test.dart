// The large changes: changing an item's option later, claim handover,
// public profiles and chat.
// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/swap_request.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/chat.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/screens/public_profile.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/claim_service.dart';
import 'package:sorty/services/item_change.dart';
import 'package:sorty/services/profile_service.dart';

import 'helpers.dart';

SortRecord item({
  String status = 'accepted',
  String recommendation = 'Donate',
  String? chosen,
  String? via,
  String? claimedBy,
  bool listed = false,
  bool keepsake = false,
  Map<String, dynamic>? firstChoice,
  DateTime? planned,
}) =>
    SortRecord(
      id: 'item1',
      userId: 'me',
      recommendation: recommendation,
      status: status,
      conditionScore: 3,
      itemType: 'Sweater',
      chosenDecision: chosen,
      completedVia: via,
      completedAt: via == null ? null : DateTime(2026, 12, 1),
      claimedBy: claimedBy,
      listed: listed,
      keepsake: keepsake,
      firstChoice: firstChoice,
      plannedDropoffAt: planned,
    );

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  group('Changing what you’ll do', () {
    test('QR check-ins, claimed and deleted items are locked; others can change', () {
      expect(ItemChange.lockedReason(item(status: 'completed', via: 'qr')), contains('QR code'));
      expect(ItemChange.lockedReason(item(claimedBy: 'someone')), contains('claimed'));
      expect(ItemChange.lockedReason(item()), isNull);
      expect(ItemChange.lockedReason(item(status: 'completed', via: 'self-report')), isNull);
      expect(ItemChange.lockedReason(item(status: 'kept', chosen: 'Keep')), isNull);
    });

    test('only a finished item offers “Not done yet”', () {
      expect(ItemChange.choicesFor(item(status: 'completed', via: 'self-report')).first, ItemChange.notDoneYet);
      expect(ItemChange.choicesFor(item()), isNot(contains(ItemChange.notDoneYet)));
    });

    test('switching to another option keeps the recommendation and saves the first answer once', () {
      final r = item(chosen: 'Donate', planned: DateTime(2026, 12, 6));
      final fields = ItemChange.update(r, const OptionChoice('Resell'), now: DateTime(2026, 12, 3));
      expect(fields['status'], 'accepted');
      expect(fields['chosenDecision'], 'Resell');
      expect(fields['firstChoice'], {'status': 'accepted', 'chosenDecision': 'Donate', 'rejected': false});
      expect(fields.containsKey('recommendedDecision'), isFalse);
      expect(fields['plannedDropoffAt'], isA<FieldValue>(), reason: 'the planned stop was for Donate');
      expect(ItemChange.logEntry(r, const OptionChoice('Resell'), DateTime(2026, 12, 3)),
          containsPair('toDecision', 'Resell'));

      final again = ItemChange.update(item(chosen: 'Resell', firstChoice: {'status': 'accepted'}), const OptionChoice('Repair'));
      expect(again.containsKey('firstChoice'), isFalse, reason: 'the first answer is never overwritten');
    });

    test('Keep, Decide later and Not done yet', () {
      final keep = ItemChange.update(item(listed: true), const OptionChoice('Keep', keepsake: true));
      expect((keep['status'], keep['chosenDecision'], keep['keepsake'], keep['listed']), ('kept', 'Keep', true, false));

      final later = ItemChange.apply(item(), const OptionChoice(ItemChange.later), now: DateTime(2026, 12, 3));
      expect((later.status, later.chosenDecision, later.decideBy), ('later', null, DateTime(2027, 1, 2)));

      final done = item(status: 'completed', via: 'self-report', chosen: 'Donate');
      final back = ItemChange.update(done, const OptionChoice(ItemChange.notDoneYet));
      expect((back['status'], back['chosenDecision']), ('accepted', 'Donate'));
      expect(back['completedVia'], isA<FieldValue>());
      expect(back.containsKey('plannedDropoffAt'), isFalse, reason: 'same destination, so the plan stays');
      final after = ItemChange.apply(done, const OptionChoice(ItemChange.notDoneYet));
      expect((after.isToDo, after.completedVia, after.changeCount), (true, null, 1));
    });

    flowTest('the detail page changes the option and shows it straight away', (tester) async {
      final saved = <Map<String, dynamic>>[];
      await tester.pumpWidget(MaterialApp(
        home: SortDetailScreen(
          record: item(chosen: 'Donate'),
          update: (id, fields) async {
            saved.add(fields);
            return true;
          },
        ),
      ));
      expect(find.text('Donate · To do'), findsOneWidget);
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      expect(find.text('Change what you’ll do'), findsOneWidget);
      // Nothing changed yet, so Save is off.
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save change')).onPressed, isNull);
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('It’s a keepsake'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save change'));
      await tester.pumpAndSettle();
      expect(saved.single['status'], 'kept');
      expect(saved.single['keepsake'], true);
      expect(find.text('Keep · keepsake'), findsOneWidget);
    });

    flowTest('a QR check-in shows why it can’t change, with no Change button', (tester) async {
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: item(status: 'completed', via: 'qr', chosen: 'Donate'))));
      expect(find.text('Donate · Done'), findsOneWidget);
      expect(find.text('Change'), findsNothing);
      expect(find.textContaining('checked this in with a QR code'), findsOneWidget);
    });
  });

  group('Claim handover', () {
    final now = DateTime.now();
    SortRecord claimed({String by = 'me', DateTime? expires, DateTime? droppedOff, String userId = 'owner', String status = 'accepted'}) =>
        record('c1', listed: true, claimedBy: by, userId: userId, status: status)
            .copyWith(claimExpiresAt: expires ?? now.add(const Duration(days: 5)), claimDroppedOffAt: droppedOff);

    test('stages, and a claim lapses after its 7 days', () {
      expect(ClaimService.stage(record('x')), isNull);
      expect(ClaimService.stage(claimed()), HandoverStage.waitingDropOff);
      expect(ClaimService.stage(claimed(droppedOff: now)), HandoverStage.readyAtHub);
      expect(ClaimService.stage(claimed(status: 'completed')), HandoverStage.done);
      final lapsed = claimed(expires: now.subtract(const Duration(hours: 1)));
      expect(ClaimService.stage(lapsed), HandoverStage.expired);
      expect(lapsed.isClaimed, isFalse, reason: 'anyone can claim it again');
      expect(ItemChange.lockedReason(lapsed), isNull, reason: 'a lapsed claim no longer locks the item');
      // Claims from before expiry dates never lapse.
      expect(record('old', claimedBy: 'me').isClaimed, isTrue);
    });

    test('the owner is told about claims waiting for a drop-off only', () {
      final list = [claimed(), claimed(droppedOff: now), claimed(expires: now.subtract(const Duration(days: 1))), record('free', listed: true)];
      expect(ClaimService.needsDropOff(list), hasLength(1));
    });

    test('codes are 6 characters with no look-alike letters', () {
      for (var i = 0; i < 50; i++) {
        expect(ClaimService.newCode(), matches(RegExp(r'^[A-HJ-NP-Z2-9]{6}$')));
      }
    });

    Future<void> openClaims(WidgetTester tester, List<SortRecord> list, FakeClaims claims, {String tab = 'My swaps', ProfileService profiles = const ProfileService()}) async {
      await tester.pumpWidget(MaterialApp(
        home: CommunityScreen(user: AppUser(uid: 'me', email: 'me@example.com'), listings: records(list), posts: FakePosts(), claims: claims, profiles: profiles),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Items'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
    }

    flowTest('requesting a swap asks the owner first, with a hub and an optional offer', (tester) async {
      final claims = FakeClaims();
      await openClaims(tester, [record('open', listed: true), record('mine', listed: true, userId: 'me', itemType: 'Shoes')], claims, tab: 'Swaps', profiles: FakeProfiles());
      await tester.tap(find.text('Request swap').first);
      await tester.pumpAndSettle();
      expect(find.text('Request a swap'), findsOneWidget);
      // Offer one of your own items back, and pick a hub.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Shoes'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('FabCycle'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Send request'));
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();
      expect(claims.calls.single, 'request open FabCycle drop-off bin · 312 Main St offer mine');
      expect(find.textContaining('Request sent'), findsOneWidget);
    });

    flowTest('a pending request shows as Requested, and can be withdrawn', (tester) async {
      final claims = FakeClaims();
      final asked = record('open', listed: true).copyWith(swapRequests: {'me': const SwapRequest(from: 'me', hub: 'FabCycle drop-off bin')});
      await openClaims(tester, [asked], claims, tab: 'Swaps');
      expect(find.text('Requested ✓'), findsOneWidget);
      await tester.tap(find.text('My swaps').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Waiting for the owner to say yes'), findsOneWidget);
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();
      expect(claims.calls, ['withdraw open']);
    });

    flowTest('a lapsed claim by someone else can be claimed again', (tester) async {
      await openClaims(tester, [claimed(by: 'someone else', expires: now.subtract(const Duration(days: 1)))], FakeClaims(), tab: 'Swaps');
      // One for each sample post, plus this one.
      expect(find.text('Request swap'), findsNWidgets(demoListings.length + 1));
      expect(find.text('Claimed ✓'), findsNothing);
    });

    flowTest('My claims: code and cancel while waiting, then “I picked it up”', (tester) async {
      final claims = FakeClaims();
      await openClaims(tester, [claimed(), claimed(droppedOff: now).copyWith(id: 'c2', itemType: 'Shoes')], claims);
      expect(find.textContaining('Waiting for the owner to drop it off'), findsOneWidget);
      expect(find.text('K7M2QX'), findsNWidgets(2));
      expect(find.text('Cancel swap'), findsOneWidget);
      await tester.tap(find.text('I picked it up'));
      await tester.pumpAndSettle();
      expect(claims.calls, ['pickedUp c2']);
    });

    flowTest('My claims shows who owns it: their profile, and a way to message them', (tester) async {
      const owner = PublicProfile(uid: 'owner', name: 'Robin');
      await openClaims(tester, [claimed()], FakeClaims(), profiles: FakeProfiles({'owner': owner}));
      expect(find.text('Robin'), findsOneWidget);
      expect(find.text('Message owner'), findsWidgets);
      await tester.tap(find.text('Robin'));
      await tester.pumpAndSettle();
      expect(find.byType(PublicProfileScreen), findsOneWidget);
    });

    flowTest('a picked-up claim can still message the owner', (tester) async {
      await openClaims(tester, [claimed(droppedOff: now).copyWith(claimPickedUpAt: now, status: 'completed')], FakeClaims());
      expect(find.text('Picked up ✓'), findsOneWidget);
      expect(find.text('Message owner'), findsOneWidget);
    });

    flowTest('a sample claim shows its sample owner and says messages are not real', (tester) async {
      await openClaims(tester, const [], FakeClaims(), tab: 'Swaps');
      await tester.tap(find.text('Request swap').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Send request'));
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();
      expect(find.textContaining('said yes to your swap'), findsOneWidget);
      await tester.tap(find.text('My swaps').first);
      await tester.pumpAndSettle();
      final owner = demoListings.first.owner;
      expect(find.text('$owner · sample member'), findsOneWidget);
      await tester.tap(find.text('Message owner'));
      await tester.pumpAndSettle();
      expect(find.textContaining('isn’t a real person'), findsOneWidget);
    });

    flowTest('My claims says when a claim lapsed', (tester) async {
      await openClaims(tester, [claimed(expires: now.subtract(const Duration(days: 1)))], FakeClaims());
      expect(find.textContaining('Expired'), findsOneWidget);
      expect(find.text('Cancel swap'), findsNothing);
    });

    flowTest('the owner sees the code, drops it off, and can end the claim', (tester) async {
      final claims = FakeClaims();
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: claimed(by: 'someone else', userId: 'me'), claims: claims)));
      await tester.pumpAndSettle();
      expect(find.text('Someone claimed this!'), findsOneWidget);
      expect(find.text('Code  K7M2QX'), findsOneWidget);
      expect(find.text('Change'), findsNothing, reason: 'claimed items are locked');
      await tester.tap(find.text('I’ve dropped it off'));
      await tester.pumpAndSettle();
      expect(find.text('Waiting for pick-up'), findsOneWidget);
      await tester.tap(find.text('End claim'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'End claim'));
      await tester.pumpAndSettle();
      expect(claims.calls, ['droppedOff c1', 'release c1']);
      expect(find.text('Waiting for pick-up'), findsNothing);
      expect(find.text('Change'), findsOneWidget, reason: 'no claim, so it can change again');
    });
  });

  group('Public profiles', () {
    final alex = PublicProfile(uid: 'alex', name: 'Alex', profileType: 'Individual', about: 'Mostly denim.', since: DateTime(2026, 11, 2));
    final board = [
      record('a1', listed: true, userId: 'alex', itemType: 'Pants / Jeans'),
      record('a2', listed: true, userId: 'alex', itemType: 'Jacket / Coat', status: 'completed'),
      record('s1', listed: true, userId: 'sam', itemType: 'Shoes'),
      record('m1', listed: true, userId: 'me', itemType: 'Sweater'),
    ];

    test('only the first name is suggested', () {
      expect(PublicProfile.firstName('Alex  Chen'), 'Alex');
      expect(PublicProfile.firstName(null), '');
    });

    flowTest('posts show the lister; without a profile, “A Sorty member”', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: CommunityScreen(
          user: AppUser(uid: 'me', email: 'me@example.com'),
          listings: records(board),
          posts: FakePosts(),
          profiles: FakeProfiles({'alex': alex}),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Items'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Swaps').first);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Listed by Alex. See their profile and items.'), findsOneWidget);
      expect(find.bySemanticsLabel('Listed by A Sorty member. See their profile and items.'), findsOneWidget);
      // A screen reader can open it too.
      expect(tester.getSemantics(find.bySemanticsLabel('Listed by Alex. See their profile and items.')),
          matchesSemantics(label: 'Listed by Alex. See their profile and items.', isButton: true, hasTapAction: true));
      expect(find.text('Listed by you'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Listed by Alex. See their profile and items.'));
      await tester.pumpAndSettle();
      expect(find.text('Mostly denim.'), findsOneWidget);
      expect(find.text('On Sorty since November 2026'), findsOneWidget);
      expect(find.text('Open to swap from Alex'), findsOneWidget);
      expect(find.text('Pants / Jeans'), findsOneWidget);
      expect(find.text('Shoes'), findsNothing, reason: 'only Alex’s items');
      expect(find.text('Jacket / Coat'), findsNothing, reason: 'handed over, so counted but not listed');
      expect(screenText(tester), contains('Swaps done'));
    });

    flowTest('swaps between you two show on their profile, either way round', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PublicProfileScreen(
          uid: 'sam',
          me: 'me',
          listings: records([record('t1', listed: true, userId: 'sam', claimedBy: 'me', itemType: 'Shoes').copyWith(status: 'completed')]),
          mine: Stream.value([record('m1', listed: true, userId: 'me', claimedBy: 'sam', itemType: 'Jacket / Coat')]),
          profiles: FakeProfiles(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Swaps with you'), findsOneWidget);
      expect(find.text('You got this from them · Handed over ✓'), findsOneWidget);
      expect(find.text('You gave this to them · In progress'), findsOneWidget);
    });

    flowTest('without a public profile, their swaps still count and show', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PublicProfileScreen(
          uid: 'sam',
          me: 'me',
          listings: records([
            // Sam gave shoes to Jo, and got a jacket from Kim.
            record('g1', listed: true, userId: 'sam', claimedBy: 'jo', itemType: 'Shoes').copyWith(status: 'completed'),
            record('r1', listed: true, userId: 'kim', claimedBy: 'sam', itemType: 'Jacket / Coat').copyWith(status: 'completed'),
            // Swapping right now.
            record('g2', listed: true, userId: 'sam', claimedBy: 'kim', itemType: 'Pants / Jeans'),
          ]),
          mine: Stream.value(const []),
          profiles: FakeProfiles(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(PublicProfile.anonymous), findsOneWidget);
      expect(find.text('Swaps done'), findsOneWidget);
      expect(find.text('2'), findsOneWidget, reason: 'one given and one received, both done');
      expect(find.text('Their swaps'), findsOneWidget);
      expect(find.text('Gave it away · Handed over ✓'), findsOneWidget);
      expect(find.text('Got it in a swap · Handed over ✓'), findsOneWidget);
      expect(find.text('Gave it away · In progress'), findsOneWidget);
    });

    flowTest('someone with no profile shows no personal details', (tester) async {
      await tester.pumpWidget(MaterialApp(home: PublicProfileScreen(uid: 'sam', listings: records(board), profiles: FakeProfiles())));
      await tester.pumpAndSettle();
      expect(find.text(PublicProfile.anonymous), findsOneWidget);
      expect(find.text('This person hasn’t made a public profile.'), findsOneWidget);
      expect(find.text('Shoes'), findsOneWidget);
      expect(find.text('Open to swap'), findsWidgets);
      expect(find.textContaining('Open to swap from'), findsNothing, reason: 'not “from A”');
    });

    flowTest('the profile sheet needs a name and returns what to publish', (tester) async {
      PublicProfile? saved;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved = await showModalBottomSheet<PublicProfile>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const PublicProfileSheet(initial: PublicProfile(uid: 'me', name: 'Riya', photoUrl: 'p.jpg')),
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Never your email or location'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Riya'), '');
      await tester.pump();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save and show')).onPressed, isNull);
      await tester.enterText(find.byType(TextField).first, 'Riya K');
      await tester.enterText(find.byType(TextField).last, 'Swaps on weekends.');
      await tester.tap(find.text('Save and show'));
      await tester.pumpAndSettle();
      expect((saved?.name, saved?.about, saved?.photoUrl), ('Riya K', 'Swaps on weekends.', 'p.jpg'));
    });
  });

  group('Chat, block and report', () {
    final sam = const PublicProfile(uid: 'sam', name: 'Sam');
    final board = [record('s1', listed: true, userId: 'sam', itemType: 'Shoes'), record('a1', listed: true, userId: 'alex', itemType: 'Sweater')];

    Future<void> openBoard(WidgetTester tester, FakeChats chats) async {
      await tester.pumpWidget(MaterialApp(
        home: CommunityScreen(
          user: AppUser(uid: 'me', email: 'me@example.com'),
          listings: records(board),
          posts: FakePosts(),
          profiles: FakeProfiles({'sam': sam}),
          chats: chats,
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Items'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Swaps').first);
      await tester.pumpAndSettle();
    }

    test('one chat per pair, unread and blocked', () {
      expect(ChatService.chatId('zed', 'amy'), 'amy_zed');
      final c = Chat(id: 'me_sam', members: const ['me', 'sam'], lastFrom: 'sam', lastAt: DateTime(2026, 12, 3, 10), readAt: {'me': DateTime(2026, 12, 3, 9)});
      expect(c.unreadFor('me'), isTrue);
      expect(c.unreadFor('sam'), isFalse, reason: 'their own message');
      expect(ChatService.blockedBy('me', [Chat(id: 'alex_me', members: const ['alex', 'me'], blockedBy: const ['me'])]), {'alex'});
    });

    flowTest('message a lister from their post', (tester) async {
      final chats = FakeChats();
      await openBoard(tester, chats);
      await tester.tap(find.widgetWithText(TextButton, 'Message').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('About: Shoes'), findsOneWidget);
      expect(find.textContaining('Don’t share your address'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Are these still available?');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(chats.calls, ['send me_sam Are these still available?']);
      expect(find.text('Are these still available?'), findsOneWidget);
    });

    flowTest('unread badge, inbox, and opening marks it read', (tester) async {
      final chats = FakeChats(
        chats: [Chat(id: 'me_sam', members: const ['me', 'sam'], itemTitle: 'Shoes', lastText: 'Yes, still here!', lastFrom: 'sam', lastAt: DateTime.now())],
        messages: {
          'me_sam': [ChatMessage(id: '1', from: 'sam', text: 'Yes, still here!', at: DateTime.now())],
        },
      );
      await openBoard(tester, chats);
      expect(find.bySemanticsLabel('Messages, 1 unread'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Messages, 1 unread'));
      await tester.pumpAndSettle();
      expect(find.text('Sam'), findsOneWidget);
      expect(find.text('Yes, still here!'), findsOneWidget);
      await tester.tap(find.text('Sam'));
      await tester.pumpAndSettle();
      expect(chats.calls, contains('read me_sam me'));
    });

    flowTest('blocking stops messages both ways and hides their posts', (tester) async {
      final chats = FakeChats();
      await openBoard(tester, chats);
      expect(find.text('Shoes'), findsWidgets);
      await tester.tap(find.widgetWithText(TextButton, 'Message').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Block'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Block'));
      await tester.pumpAndSettle();
      expect(chats.calls, ['block me_sam']);
      expect(find.text('You blocked them, so neither of you can send messages.'), findsOneWidget);
      expect(find.byTooltip('Send'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Shoes'), findsNothing, reason: 'their posts are hidden');
      expect(find.text('Sweater'), findsWidgets);
    });

    flowTest('if they blocked you, you can’t reply and aren’t told why', (tester) async {
      final chats = FakeChats(chats: [Chat(id: 'me_sam', members: const ['me', 'sam'], blockedBy: const ['sam'])]);
      await tester.pumpWidget(MaterialApp(home: ChatScreen(me: 'me', other: 'sam', chats: chats, profiles: FakeProfiles({'sam': sam}))));
      await tester.pumpAndSettle();
      expect(find.text('You can’t reply to this conversation.'), findsOneWidget);
      expect(find.text('Unblock'), findsNothing);
    });

    flowTest('a report needs a reason, and can block too', (tester) async {
      final chats = FakeChats();
      await tester.pumpWidget(MaterialApp(home: ChatScreen(me: 'me', other: 'sam', chats: chats, profiles: FakeProfiles({'sam': sam}))));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Send report')).onPressed, isNull);
      await tester.tap(find.text(reportReasons[2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send report'));
      await tester.pumpAndSettle();
      expect(chats.calls, ['report sam ${reportReasons[2]}', 'block me_sam']);
      expect(find.textContaining('A reviewer will look'), findsOneWidget);
    });
  });
}
