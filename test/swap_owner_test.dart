import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/swap_request.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/services/profile_service.dart';

import 'helpers.dart';

void main() {
  testWidgets('the owner sees swap requests and says yes to one; the rest get no thanks', (tester) async {
    final claims = FakeClaims();
    final item = record('item', listed: true, userId: 'me').copyWith(swapRequests: {
      'a': const SwapRequest(from: 'a', hub: 'FabCycle drop-off bin', offerTitle: 'Blue scarf', note: 'Love this!'),
      'b': const SwapRequest(from: 'b', hub: 'Kits Community Centre front desk'),
    });
    await tester.pumpWidget(MaterialApp(
      home: SortDetailScreen(
        record: item,
        claims: claims,
        profiles: FakeProfiles({'a': const PublicProfile(uid: 'a', name: 'Ana')}),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('2 swap requests'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('2 swap requests'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('“Love this!”'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Offers in return: Blue scarf'), findsOneWidget);
    expect(find.text('“Love this!”'), findsOneWidget);
    // Press it directly: on a small test screen it can sit under the bottom bar.
    tester.widget<FilledButton>(find.ancestor(of: find.text('Say yes').first, matching: find.byType(FilledButton))).onPressed!();
    await tester.pumpAndSettle();
    expect(claims.calls.first, startsWith('accept item'));
    expect(claims.calls.where((c) => c.startsWith('decline')), hasLength(1));
    expect(find.textContaining('Swap agreed!'), findsOneWidget);
  });

  testWidgets('a finished item is not under Open to swap, even if it was posted', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MySortsScreen(records: records([
        record('open', listed: true, itemType: 'Jacket / Coat'),
        record('done', listed: true, status: 'completed', itemType: 'Sweater'),
      ])),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Open to swap (1)'), findsOneWidget);
  });
}
