import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/screens/welcome/tutorial.dart';

void main() {
  testWidgets('four steps: scan, plan the drop-off, swap, earn points; ends on Start sorting', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(home: TutorialScreen(onDone: (v) => result = v)));
    expect(find.text('Scan an item'), findsOneWidget);
    expect(find.text('Sort tab → add front and back photos → Scan now'), findsOneWidget, reason: 'each step says where it is in the app');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Plan the drop-off'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get clothes by swapping'), findsOneWidget);
    expect(find.text('Community tab → Swaps → Request swap'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Earn points, see your impact'), findsOneWidget);
    await tester.tap(find.text('Start sorting'));
    expect(result, isTrue);
  });

  testWidgets('skipping on first open does not start sorting', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(home: TutorialScreen(onDone: (v) => result = v)));
    await tester.tap(find.text('Skip'));
    expect(result, isFalse);
  });

  testWidgets('opened again from Home it closes with Got it', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(home: TutorialScreen(firstTime: false, onDone: (v) => result = v)));
    expect(find.text('Close'), findsOneWidget);
    for (var i = 0; i < tutorialSteps.length - 1; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Got it'));
    expect(result, isFalse);
  });
}
