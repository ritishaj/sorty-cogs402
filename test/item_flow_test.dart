// Each item is in one stage, and only that stage's actions are offered, so
// flows can't collide (changing a sold item, dropping off a claimed one,
// offering an item after "Decide later", and so on).
// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/screens/sort_result.dart';
import 'package:sorty/services/item_change.dart';
import 'package:sorty/services/item_flow.dart';

import 'helpers.dart';

SortRecord item(String status, {String decision = 'Donate', String? via, String? claimedBy, bool listed = false, bool deleted = false}) =>
    record('i', status: status, listed: listed, claimedBy: claimedBy, userId: 'me').copyWith(
      chosenDecision: decision,
      completedVia: via,
      deleted: deleted,
      claimExpiresAt: claimedBy == null ? null : DateTime.now().add(const Duration(days: 3)),
    );

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  group('stages', () {
    test('each item is in exactly one stage', () {
      expect(ItemFlow.stage(item('suggested')), ItemStage.undecided);
      expect(ItemFlow.stage(item('rejected')), ItemStage.undecided);
      expect(ItemFlow.stage(item('later')), ItemStage.later);
      expect(ItemFlow.stage(item('accepted')), ItemStage.planned);
      expect(ItemFlow.stage(item('accepted', claimedBy: 'sam', listed: true)), ItemStage.handover);
      expect(ItemFlow.stage(item('kept', decision: 'Keep')), ItemStage.kept);
      expect(ItemFlow.stage(item('completed', via: 'self-report')), ItemStage.done);
      expect(ItemFlow.stage(item('completed', deleted: true)), ItemStage.deleted, reason: 'deleted wins over done');
    });
  });

  group('done items', () {
    final sold = item('completed', decision: 'Resell', via: 'self-report');

    test('a sold item can only be undone, not switched to another option', () {
      expect(ItemChange.lockedReason(sold), isNull);
      expect(ItemFlow.onlyUndo(sold), isTrue);
      expect(ItemChange.choicesFor(sold), [ItemChange.notDoneYet]);
    });

    test('checked in or handed over: nothing at all', () {
      expect(ItemChange.lockedReason(item('completed', via: 'qr')), contains('QR code'));
      expect(ItemChange.lockedReason(item('completed', via: 'handover')), contains('handed over'));
    });

    test('no listing, no marking done, no bag, and details are frozen', () {
      expect(ItemFlow.canList(sold), isFalse);
      expect(ItemFlow.canMarkDone(sold), isFalse);
      expect(sold.inBag, isFalse);
      expect(ItemFlow.canEditDetails(sold), isFalse);
      expect(ItemFlow.canRename(sold), isTrue, reason: 'the name is always theirs');
    });
  });

  group('claimed items', () {
    final claimed = item('accepted', claimedBy: 'sam', listed: true);

    test('leave the bag, so they aren’t dropped off or checked in somewhere else', () {
      expect(claimed.inBag, isFalse);
      expect(ItemFlow.inBag(claimed), isFalse);
      expect(ItemFlow.canMarkDone(claimed), isFalse);
    });

    test('can’t be changed, unlisted or have their details edited', () {
      expect(ItemChange.lockedReason(claimed), contains('claimed'));
      expect(ItemFlow.canList(claimed), isFalse);
      expect(ItemFlow.canEditDetails(claimed), isFalse);
    });

    test('can’t be claimed a second time', () {
      expect(ItemFlow.canBeClaimed(claimed, 'alex'), isFalse);
    });
  });

  group('Up for grabs', () {
    test('only a planned item can be listed or claimed', () {
      expect(ItemFlow.canList(item('accepted')), isTrue);
      for (final r in [item('kept', decision: 'Keep'), item('later'), item('rejected'), item('completed', via: 'self-report')]) {
        expect(ItemFlow.canList(r), isFalse, reason: r.status);
        expect(ItemFlow.canBeClaimed(r.copyWith(listed: true), 'alex'), isFalse, reason: r.status);
      }
      expect(ItemFlow.canBeClaimed(item('accepted', listed: true), 'alex'), isTrue);
      expect(ItemFlow.canBeClaimed(item('accepted', listed: true), 'me'), isFalse, reason: 'not your own');
    });

    test('a lingering listed flag doesn’t put kept, done or deleted items on the board', () {
      expect(item('kept', decision: 'Keep', listed: true).onBoard, isFalse);
      expect(item('completed', via: 'self-report', listed: true).onBoard, isFalse);
      expect(item('accepted', listed: true, deleted: true).onBoard, isFalse);
      expect(item('accepted', listed: true).onBoard, isTrue);
    });
  });

  group('the item page', () {
    flowTest('a sold item offers only “Not done yet?”, with no Up for grabs or mark-done', (tester) async {
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: item('completed', decision: 'Resell', via: 'self-report'))));
      expect(find.text('Change'), findsNothing);
      expect(find.text('Up for grabs'), findsNothing);
      expect(find.text('I sold it'), findsNothing);
      await tester.tap(find.text('Not done yet?'));
      await tester.pumpAndSettle();
      final sheet = find.byType(ChangeOptionSheet);
      expect(find.descendant(of: sheet, matching: find.text(ItemChange.notDoneYet)), findsOneWidget);
      for (final other in ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep', ItemChange.later]) {
        expect(find.descendant(of: sheet, matching: find.text(other)), findsNothing, reason: other);
      }
    });

    flowTest('a sold item’s type, size and colour can’t be edited, but its name can', (tester) async {
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: item('completed', decision: 'Resell', via: 'self-report'))));
      await tester.tap(find.byTooltip('Edit item'));
      await tester.pumpAndSettle();
      expect(find.textContaining('can’t change once an item is done or claimed'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    flowTest('a claimed item can’t be marked done, changed or unlisted', (tester) async {
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: item('accepted', claimedBy: 'sam', listed: true), claims: FakeClaims())));
      await tester.pumpAndSettle();
      expect(find.text('Change'), findsNothing);
      expect(find.text('I dropped it off'), findsNothing);
      expect(find.widgetWithText(SwitchListTile, 'Up for grabs'), findsNothing);
    });

    flowTest('a kept item can’t be listed', (tester) async {
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: item('kept', decision: 'Keep'))));
      expect(find.widgetWithText(SwitchListTile, 'Up for grabs'), findsNothing);
      expect(find.text('Change'), findsOneWidget);
    });

    flowTest('a planned item has every action', (tester) async {
      await tester.pumpWidget(MaterialApp(home: SortDetailScreen(record: item('accepted'))));
      expect(find.text('Change'), findsOneWidget);
      expect(find.text('I dropped it off'), findsOneWidget);
      expect(find.widgetWithText(SwitchListTile, 'Up for grabs'), findsOneWidget);
    });
  });

  group('the result screen', () {
    flowTest('after Decide later, offering and other answers close', (tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
      await tester.pumpAndSettle();
      expect(find.text('Leave it at a hub'), findsOneWidget);
      await tester.tap(find.text('Decide later'));
      await tester.pumpAndSettle();
      expect(find.text('Leave it at a hub'), findsNothing);
      expect(find.text('Use the usual drop-off'), findsNothing);
      expect(find.text('Offer'), findsNothing);
      expect(find.text('Not quite right'), findsNothing);
      expect(find.textContaining('offering it is paused'), findsOneWidget);
      expect(gateway.outcomes.single.status, 'later', reason: 'nothing else was saved');
    });

    flowTest('after accepting, the option is fixed and Not quite right is gone', (tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go with Donate'));
      await tester.pumpAndSettle();
      // Close the "where to take it" sheet.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Not quite right'), findsNothing);
      expect(find.text('Decide later'), findsNothing);
      await tester.tap(find.text('Resell').first);
      await tester.pumpAndSettle();
      expect(find.text('You chose Donate.'), findsOneWidget);
    });
  });
}
