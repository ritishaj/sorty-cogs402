// Screen-level checks for how Sort and the result screen behave. Saving and
// the photo picker are faked, so nothing reaches the live project.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sorty/screens/sort_clothes.dart';
import 'package:sorty/screens/sort_result.dart';
import 'package:sorty/services/sort_gateway.dart';

import 'helpers.dart';

void main() {
  setUp(noLocation);
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    ImagePickerPlatform.instance = FakeImagePicker();
  });

  group('Sort screen', () {
    flowTest('asks for the front photo first, and the main button opens the front chooser', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      expect(find.text('Add the front'), findsOneWidget);
      await tester.tap(find.text('Add the front'));
      await tester.pumpAndSettle();
      expect(find.text('Photo of the front'), findsOneWidget);
      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Choose from photos'), findsOneWidget);
    });

    flowTest('each photo box opens the chooser for its own side', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Photo of the back'), findsOneWidget);
    });

    flowTest('three square slots: front and back required, brand tag optional', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      expect(find.text('Required'), findsNWidgets(2));
      expect(find.text('Optional'), findsOneWidget);
      await tester.tap(find.text('Brand tag'));
      await tester.pumpAndSettle();
      expect(find.text('Photo of the brand tag'), findsOneWidget);
    });

    flowTest('each details card says whether it changes the advice', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      expect(find.textContaining('This changes the advice'), findsNWidgets(2)); // damage, brand
      expect(find.textContaining('not the advice'), findsOneWidget); // item type
      expect(find.textContaining('doesn’t change the advice'), findsOneWidget); // material
    });

    flowTest('damage chips show their severity choices and can be cleared', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      expect(find.text('Tear'), findsNothing);
      await tester.tap(find.text('Yes, there is'));
      await tester.pump();
      await tester.tap(find.text('Tear'));
      await tester.pump();
      expect(find.text('How many tears?'), findsOneWidget);
      await tester.tap(find.text('Tear').first);
      await tester.pump();
      expect(find.text('How many tears?'), findsNothing);
    });

    flowTest('“No damage” and damage types replace each other', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      bool selected(String label) => tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;
      await tester.tap(find.text('Yes, there is'));
      await tester.pump();
      await tester.tap(find.text('Tear'));
      await tester.pump();
      await tester.tap(find.text('No damage'));
      await tester.pump();
      expect(selected('No damage'), isTrue);
      expect(find.text('Tear'), findsNothing);
      expect(find.text('How many tears?'), findsNothing);
      await tester.tap(find.text('Yes, there is'));
      await tester.pump();
      await tester.tap(find.text('Stain'));
      await tester.pump();
      expect(selected('No damage'), isFalse);
      expect(selected('Stain'), isTrue);
    });

    flowTest('materials can be picked from the list or typed', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
      await tester.tap(find.byTooltip('Pick a material'));
      await tester.pumpAndSettle();
      expect(find.text('Don’t know'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
      await tester.tap(find.text('Viscose / rayon'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Viscose / rayon'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Viscose / rayon'), 'hemp');
      await tester.pump();
      expect(find.widgetWithText(TextField, 'hemp'), findsOneWidget);
    });
  });

  group('Scanning', () {
    Future<void> addPhotos(WidgetTester tester) async {
      for (final button in ['Add the front', 'Add the back']) {
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose from photos'));
        await tester.pumpAndSettle();
      }
    }

    Future<FakeGateway> open(WidgetTester tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: SortClothesScreen(gateway: gateway))));
      await addPhotos(tester);
      return gateway;
    }

    Future<void> scan(WidgetTester tester) async {
      await tester.tap(find.text('Scan now'));
      await tester.pumpAndSettle();
    }

    flowTest('is blocked until the damage question is answered', (tester) async {
      final gateway = await open(tester);
      await scan(tester);
      expect(find.byType(SortResultScreen), findsNothing);
      expect(find.textContaining('and what applies'), findsOneWidget);
      expect(gateway.saves, isEmpty);
    });

    flowTest('with “No damage” gives the same advice as before', (tester) async {
      final gateway = await open(tester);
      await tester.tap(find.text('No damage'));
      await tester.pump();
      await scan(tester);
      expect(find.byType(SortResultScreen), findsOneWidget);
      expect(find.text('5 out of 5 · Excellent'), findsOneWidget);
      expect(gateway.saves.single.decision, 'Donate');
    });

    flowTest('shows the Working out step with what you entered, then the result', (tester) async {
      await open(tester);
      await tester.tap(find.text('No damage'));
      await tester.pump();
      await tester.tap(find.text('Scan now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Working out your result'), findsOneWidget);
      expect(find.text('From the damage and brand you entered. Photos aren’t assessed.'), findsOneWidget);
      expect(find.text('Analysis'), findsNothing);
      expect(find.textContaining(RegExp(r'^\d+%$')), findsNothing);
      expect(find.text('Checking the damage you entered…'), findsOneWidget);
      expect(find.text('No brand given'), findsOneWidget);
      expect(find.byType(SortResultScreen), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(SortResultScreen), findsOneWidget);
    });

    flowTest('skips the Working out step when the phone asks for reduced motion', (tester) async {
      final gateway = FakeGateway();
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: SortClothesScreen(gateway: gateway)),
        ),
      ));
      await addPhotos(tester);
      await tester.tap(find.text('No damage'));
      await tester.pump();
      await tester.tap(find.text('Scan now'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Checking the damage you entered…'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(SortResultScreen), findsOneWidget);
    });

    flowTest('going back and rescanning updates the same record and keeps entries', (tester) async {
      final gateway = await open(tester);
      await tester.tap(find.text('No damage'));
      await tester.enterText(find.widgetWithText(TextField, 'e.g. Levi’s, Patagonia, H&M'), 'Patagonia');
      await tester.pump();
      await scan(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Patagonia'), findsOneWidget);
      await tester.tap(find.text('Yes, there is'));
      await tester.pump();
      await tester.tap(find.text('Missing Button'));
      await tester.pump();
      await scan(tester);
      expect(gateway.saves.length, 2);
      expect(gateway.saves[1].id, gateway.saves[0].id);
      expect(gateway.saves.map((s) => s.firstSave), [true, false]);
      expect(gateway.saves.map((s) => s.decision), ['Resell', 'Repair']);
    });

    flowTest('after “Sort another item” the form is empty and a new record starts', (tester) async {
      final gateway = await open(tester);
      await tester.tap(find.text('No damage'));
      await tester.pump();
      await scan(tester);
      await tester.tap(find.text('Go with Donate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to my bag for later'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sort another item'));
      await tester.pumpAndSettle();
      expect(find.text('Add the front'), findsOneWidget);
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'No damage')).selected, isFalse);
      await addPhotos(tester);
      await tester.tap(find.text('No damage'));
      await tester.pump();
      await scan(tester);
      expect(gateway.saves[1].id, isNot(gateway.saves[0].id));
      expect(gateway.saves[1].firstSave, isTrue);
    });
  });

  group('Result screen', () {
    /// Opens the result on top of another page, so "leaving" can be seen.
    Future<FakeGateway> open(WidgetTester tester, [FakeGateway? fake]) async {
      final gateway = fake ?? FakeGateway();
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortResultScreen(sortData: sampleSort(), gateway: gateway))),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return gateway;
    }

    Future<void> tapAndSettle(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    flowTest('starts on the recommendation with all five options, Accept and Reject', (tester) async {
      await open(tester);
      for (final o in ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep']) {
        expect(find.text(o), findsWidgets);
      }
      expect(find.text('Go with Donate'), findsOneWidget);
      expect(find.text('Not quite right'), findsOneWidget);
      expect(find.text('Recommended'), findsOneWidget);
    });

    flowTest('shows the recommendation card and the reasons as points', (tester) async {
      await open(tester);
      expect(find.text('Sorty recommends'), findsOneWidget);
      expect(find.text('3 out of 5 · Good'), findsOneWidget);
      expect(find.text('Why this decision'), findsOneWidget);
      expect(find.text('What you told us'), findsOneWidget);
      expect(find.text('No damage'), findsOneWidget);
      expect(find.text('No brand given'), findsOneWidget);
      expect(find.textContaining('doesn’t assess your photos'), findsOneWidget);
    });

    flowTest('picking another option changes what Accept will do', (tester) async {
      await open(tester);
      await tester.tap(find.text('Repair'));
      await tester.pump();
      expect(find.text('Go with Repair'), findsOneWidget);
    });

    flowTest('accepting removes Not quite right and locks the choice', (tester) async {
      await open(tester);
      await tester.tap(find.text('Go with Donate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to my bag for later'));
      await tester.pumpAndSettle();
      expect(find.text('Accepted ✓'), findsOneWidget);
      expect(find.text('Sort another item'), findsOneWidget);
      expect(find.text('Not quite right'), findsNothing);
      expect(find.text('Open my clear-out bag'), findsOneWidget);
      await tester.tap(find.text('Repair'));
      await tester.pump();
      expect(find.text('You chose Donate.'), findsOneWidget);
    });

    flowTest('keeping an item skips the clear-out bag', (tester) async {
      await open(tester);
      await tester.tap(find.text('Keep'));
      await tester.pump();
      await tester.tap(find.text('I’ll keep it'));
      await tester.pumpAndSettle();
      expect(find.text('Keeping it ✓'), findsOneWidget);
      expect(find.text('Open my clear-out bag'), findsNothing);
    });

    flowTest('Reject opens the reason form', (tester) async {
      await open(tester);
      await tester.tap(find.text('Not quite right'));
      await tester.pumpAndSettle();
      expect(find.text('Send'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    flowTest('Home, Sort another item and See all items are always there', (tester) async {
      await open(tester);
      for (final way in ['Home', 'Sort another item', 'See all items']) {
        expect(find.text(way), findsOneWidget);
      }
      await tapAndSettle(tester, 'Go with Donate');
      await tapAndSettle(tester, 'Save to my bag for later');
      await tapAndSettle(tester, 'Home');
      expect(find.byType(SortResultScreen), findsNothing);
    });
  });

  testWidgets('the button is pinned in all three states, and the last card stops above it', (tester) async {
    phone(tester, width: 390, height: 700);
    ImagePickerPlatform.instance = FakeImagePicker();
    await tester.pumpWidget(const MaterialApp(home: SortClothesScreen()));
    await tester.pump();

    Future<void> scroll(double by) async {
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView).first, Offset(0, by));
        await tester.pumpAndSettle();
      }
    }

    Rect? pinned;
    for (final label in ['Add the front', 'Add the back', 'Scan now']) {
      final button = find.widgetWithText(FilledButton, label);
      await scroll(600);
      pinned ??= tester.getRect(button);
      expect(tester.getRect(button), pinned, reason: '$label, top of the page');
      await scroll(-600);
      expect(tester.getRect(button), pinned, reason: '$label, bottom of the page');
      final lastCard = find.ancestor(of: find.text('Add material'), matching: find.byType(SoftCard));
      expect(pinned.top - tester.getRect(lastCard).bottom, inInclusiveRange(0, 32), reason: label);
      if (label != 'Scan now') {
        await tester.tap(button);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose from photos'));
        await tester.pumpAndSettle();
      }
    }
  });

  flowTest('the brand field suggests brands, and keeps other text as typed', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SortClothesScreen())));
    final field = find.widgetWithText(TextField, 'e.g. Levi’s, Patagonia, H&M');
    await tester.enterText(field, 'patag');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Patagonia'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Patagonia'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Patagonia'), 'Grandma Knits');
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNothing);
    expect(find.widgetWithText(TextField, 'Grandma Knits'), findsOneWidget);
  });

  test('brand names with a full stop stay on one line', () {
    expect(reasonPoints('No damage. Dr. Martens usually sells well secondhand.'), ['No damage.', 'Dr. Martens usually sells well secondhand.']);
    expect(reasonPoints('No damage. RW&Co. doesn’t usually resell for much, so it’ll do more good donated.').length, 2);
  });

  flowTest('organizations can only be offered directly or skipped for the usual drop-off', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: FakeGateway())));
    await tester.pumpAndSettle();
    expect(find.text('Leave it at a hub'), findsNothing);
    expect(find.text('Use the usual drop-off'), findsOneWidget);
    expect(find.text('Offer'), findsWidgets);
  });

  flowTest('Offer for swap lists the item, and it can be taken off again', (tester) async {
    final gateway = FakeGateway();
    await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
    await tester.pumpAndSettle();
    final swap = find.text('Offer for swap');
    await tester.scrollUntilVisible(swap, 200);
    await tester.tap(swap);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Offer for swap'));
    await tester.pumpAndSettle();
    expect(gateway.outcomes.last.status, 'accepted');
    expect(gateway.outcomes.last.extra['listed'], true);
    expect(find.text('Offered for swap ✓'), findsOneWidget);
    expect(find.text('Decide later'), findsNothing);
    final off = find.text('Take it off Swaps');
    await tester.scrollUntilVisible(off, 200);
    await tester.tap(off);
    await tester.pumpAndSettle();
    expect(gateway.outcomes.last.extra['listed'], false);
    expect(find.text('Decide later'), findsOneWidget);
  });

  flowTest('an offer to an organization can be withdrawn', (tester) async {
    final gateway = FakeGateway();
    await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: gateway)));
    await tester.pumpAndSettle();
    final offer = find.text('Offer').first;
    await tester.scrollUntilVisible(offer, 200);
    await tester.tap(offer);
    await tester.pumpAndSettle();
    expect(find.textContaining('Reserved for'), findsOneWidget);
    final withdraw = find.text('Withdraw offer');
    await tester.scrollUntilVisible(withdraw, 200);
    await tester.tap(withdraw);
    await tester.pumpAndSettle();
    expect(find.textContaining('Reserved for'), findsNothing);
    expect(gateway.outcomes.last.extra['offeredTo'], isNull);
    expect(gateway.outcomes.last.status, 'suggested');
    expect(find.text('Use the usual drop-off'), findsOneWidget);
  });

  group('Save feedback', () {
    Future<FakeGateway> open(WidgetTester tester, FakeGateway gateway) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortResultScreen(sortData: sampleSort(), gateway: gateway))),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return gateway;
    }

    Future<void> tapAndSettle(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    flowTest('nothing is shown when saving works', (tester) async {
      await open(tester, FakeGateway());
      expect(find.text('Retry'), findsNothing);
    });

    flowTest('a failed save shows, and Retry saves the item before the choice', (tester) async {
      final g = await open(tester, FakeGateway(saves: [SaveResult.failed], outcomes: [false]));
      expect(find.textContaining('couldn’t confirm this sort was saved'), findsOneWidget);
      await tapAndSettle(tester, 'Go with Donate');
      await tapAndSettle(tester, 'Save to my bag for later');
      await tapAndSettle(tester, 'Retry');
      expect(g.saves.length, 2);
      expect(g.saves[1].firstSave, isTrue, reason: 'nothing was created the first time');
      expect(g.saves[1].id, g.saves[0].id);
      expect(g.outcomes.map((o) => o.status), ['accepted', 'accepted']);
      expect(find.text('Retry'), findsNothing);
    });

    flowTest('a missing photo shows, and Retry uploads photos only', (tester) async {
      final g = await open(tester, FakeGateway(saves: [SaveResult.photosMissing]));
      expect(find.textContaining('a photo didn’t upload'), findsOneWidget);
      await tapAndSettle(tester, 'Retry');
      expect(g.photoRetryCount, 1);
      expect(g.saves.length, 1, reason: 'the item itself is not written again');
      expect(find.text('Retry'), findsNothing);
    });

    flowTest('retrying photos doesn’t save a choice again (that would move its time)', (tester) async {
      final g = await open(tester, FakeGateway(saves: [SaveResult.photosMissing]));
      await tapAndSettle(tester, 'Go with Donate');
      await tapAndSettle(tester, 'Save to my bag for later');
      await tapAndSettle(tester, 'Retry');
      expect(g.photoRetryCount, 1);
      expect(g.outcomes.length, 1);
    });

    flowTest('a retry that fails keeps the warning', (tester) async {
      await open(tester, FakeGateway(saves: [SaveResult.photosMissing], photoRetries: [SaveResult.photosMissing]));
      await tapAndSettle(tester, 'Retry');
      expect(find.text('Retry'), findsOneWidget);
    });

    flowTest('rejecting stays put and doesn’t claim success when the save fails', (tester) async {
      await open(tester, FakeGateway(outcomes: [false]));
      await tapAndSettle(tester, 'Not quite right');
      await tapAndSettle(tester, 'Send');
      expect(find.byType(SortResultScreen), findsOneWidget);
      expect(find.text('Thanks, your feedback was saved.'), findsNothing);
      expect(find.textContaining('couldn’t confirm your choice'), findsOneWidget);
      await tapAndSettle(tester, 'Retry');
      expect(find.byType(SortResultScreen), findsNothing);
      expect(find.text('Thanks, your feedback was saved.'), findsOneWidget);
    });

    flowTest('rejecting leaves once the save works', (tester) async {
      final g = await open(tester, FakeGateway());
      await tapAndSettle(tester, 'Not quite right');
      await tapAndSettle(tester, 'Send');
      expect(find.byType(SortResultScreen), findsNothing);
      expect(g.outcomes.single.status, 'rejected');
    });

    flowTest('rejecting for another drop-off option asks where to take it first', (tester) async {
      final g = await open(tester, FakeGateway());
      await tapAndSettle(tester, 'Not quite right');
      // The chip in the feedback sheet, not the option tile behind it.
      await tester.ensureVisible(find.text('Recycle').last);
      await tester.tap(find.text('Recycle').last);
      await tester.pumpAndSettle();
      await tapAndSettle(tester, 'Send');
      expect(find.text('Where to take it'), findsOneWidget);
      expect(find.text('Nearest spot to recycle it'), findsOneWidget);
      await tapAndSettle(tester, 'Save to my bag for later');
      expect(find.byType(SortResultScreen), findsNothing);
      expect(g.outcomes.first.status, 'accepted');
      expect(g.outcomes.first.extra['rejectInstead'], 'Recycle');
    });
  });

  test('reasons split into one point per sentence', () {
    expect(reasonPoints('No damage. Patagonia usually sells well secondhand.'), ['No damage.', 'Patagonia usually sells well secondhand.']);
    expect(reasonPoints('A missing button is one of the easiest fixes.'), ['A missing button is one of the easiest fixes.']);
    expect(reasonPoints(''), isEmpty);
  });

  flowTest('the item can be renamed right from the result screen', (tester) async {
    final g = FakeGateway();
    await tester.pumpWidget(MaterialApp(home: SortResultScreen(sortData: sampleSort(), gateway: g)));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Old faithful');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Old faithful'), findsOneWidget);
    expect(g.names, ['Old faithful']);
    expect(g.outcomes.where((o) => o.extra.containsKey('name')), isEmpty);
  });
}
