import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/widgets/celebration.dart';

void main() {
  test('titles match what was done', () {
    expect(celebrationTitle(const [Finished(decision: 'Resell')]), 'Sold! 🎉');
    expect(celebrationTitle(const [Finished(decision: 'Donate')]), 'Dropped off! 🎉');
    expect(celebrationTitle(const [Finished(decision: 'Donate', offered: true)]), 'Handed over! 🎉');
    expect(celebrationTitle(const [Finished(decision: 'Donate'), Finished(decision: 'Recycle')]), '2 items done! 🎉');
  });

  test('funny lines use the item: showers, car naps, weight, cash', () {
    final lines = {for (var i = 0; i < 200; i++) funnyLine(const [Finished(decision: 'Resell', itemType: 'Sweater', resaleDollars: 20)], random: Random(i))};
    expect(lines.any((l) => l.contains('shower')), isTrue);
    expect(lines.any((l) => l.contains('km')), isTrue);
    expect(lines.any((l) => l.contains('basketball')), isTrue); // a 0.575 kg sweater
    expect(lines.any((l) => l.contains('\$20')), isTrue);
  });

  test('recycled items get no water or cash lines', () {
    for (var i = 0; i < 50; i++) {
      final l = funnyLine(const [Finished(decision: 'Recycle', itemType: 'Top / T-shirt')], random: Random(i));
      expect(l, contains('smartphone'));
    }
  });

  testWidgets('the pop-up shows the title and a line, and closes on Nice!', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => TextButton(onPressed: () => celebrate(context, const [Finished(decision: 'Repair', itemType: 'Sweater')]), child: const Text('go'))),
    ));
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Fixed it! 🎉'), findsOneWidget);
    await tester.tap(find.text('Nice!'));
    await tester.pumpAndSettle();
    expect(find.text('Fixed it! 🎉'), findsNothing);
  });
  test('getting something through a swap has its own title and lines', () {
    expect(celebrationTitle(const [Finished(decision: 'SwapIn')]), 'Swapped in! 🎉');
    expect(funnyLine(const [Finished(decision: 'SwapIn')], random: Random(1)), isNotEmpty);
  });
}
