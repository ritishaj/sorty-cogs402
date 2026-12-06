import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/history_screen.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/rewards_service.dart';

import 'helpers.dart';

SortRecord done(String id, {bool deleted = false, String itemType = 'Sweater'}) =>
    record(id, status: 'completed', itemType: itemType).copyWith(deleted: deleted, completedAt: DateTime(2026, 12, 1));

void main() {
  test('items deleted from history no longer count toward impact or hangers', () {
    final kept = done('a');
    final gone = done('b', deleted: true);
    expect(ImpactService.completed([kept, gone]).kgDiverted, ImpactService.completed([kept]).kgDiverted);
    expect(ImpactService.hangersFreed([kept, gone]), 1);
  });

  test('a checked-in item deleted from history loses its points', () {
    SortRecord checkedIn(String id, {bool deleted = false}) =>
        done(id, deleted: deleted).copyWith(completedVia: 'qr');
    final before = RewardsState(records: [checkedIn('a'), checkedIn('b')], goals: const [], redemptions: const []);
    final after = RewardsState(records: [checkedIn('a'), checkedIn('b', deleted: true)], goals: const [], redemptions: const []);
    expect(before.balance, 2 * RewardsService.pointsCheckIn);
    expect(after.balance, RewardsService.pointsCheckIn);
  });

  testWidgets('history lists finished items and deleting one takes it off', (tester) async {
    final deleted = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: HistoryScreen(
        records: records([done('a', itemType: 'Sweater'), done('b', itemType: 'Pants / Jeans'), record('c')]),
        onDelete: (r) async {
          deleted.add(r.id);
          return true;
        },
      ),
    ));
    await tester.pump();

    expect(find.text('Sweater'), findsOneWidget);
    expect(find.text('Pants / Jeans'), findsOneWidget);
    // Not finished yet, so not in history.
    expect(find.textContaining('2 items'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Sweater from history'));
    await tester.pumpAndSettle();
    expect(find.text('Delete from history?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(deleted, ['a']);
    expect(find.text('Sweater'), findsNothing);
    expect(find.textContaining('1 item ·'), findsOneWidget);
  });
}
