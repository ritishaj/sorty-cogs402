// Screen-level checks for the first screen, the five tabs and Home's cards, so
// design changes can be compared against them. Firebase is faked and nobody is
// signed in, so nothing is read from or written to the live project. States
// that need saved items (like a full clear-out bag) are checked by hand.
// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/screens/settings/settings_screen.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/data/prompts.dart';
import 'package:sorty/screens/home.dart' show careTips;
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/welcome/start.dart';
import 'package:sorty/screens/welcome/welcome.dart';

/// Tests can't load the app's fonts, so text is drawn with a much wider
/// stand-in and rows overflow. Only that one error is ignored.
import 'helpers.dart';

void _flow(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 2400);
    addTearDown(tester.view.reset);
    final report = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed by')) report?.call(details);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = report;
    }
  });
}

/// The title of whichever tab is showing. Hidden tabs are skipped by finders.
const _tabMarkers = ['Clear out, swap in', 'Community', 'Sort your clothes', 'Closet', 'Profile'];
const _tabNames = ['Home', 'Community', 'Sort', 'Closet', 'Profile'];

void main() {
  setUp(noLocation);
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  _flow('the first screen button opens sign-in', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StartScreen()));
    await tester.tap(find.text('Divert your clothes now'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MainNavigation(key: MainNavigation.navigationKey, user: AppUser(uid: 'test', email: 'test@example.com')),
    ));
    await tester.pump();
  }

  /// The tab bar entry, found by its accessibility label.
  Finder tab(String name) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == name && w.properties.button == true);

  _flow('each of the five tabs opens its own screen', (tester) async {
    await openApp(tester);
    for (var i = _tabNames.length - 1; i >= 0; i--) {
      await tester.tap(tab(_tabNames[i]));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(_tabMarkers[i]), findsWidgets, reason: '${_tabNames[i]} tab');
      expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, i);
    }
  });

  _flow('Home: the Sort card opens the Sort tab', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Sort my clothes!'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, MainNavigationState.sortTab);
  });

  _flow('Home: the progress card opens Your impact', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Nothing finished yet'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StatsScreen), findsOneWidget);
  });

  _flow('Settings: Your impact opens the impact page', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.tap(find.text('Your impact'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StatsScreen), findsOneWidget);
  });

  _flow('Home is just: next step, Sort, the bag, progress (no shortcuts, tips, recent items or events)', (tester) async {
    await openApp(tester);
    expect(find.text('Your progress'), findsOneWidget);
    // The bag card comes right after the Find a swap button.
    expect(find.text('Your clear-out bag'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Your clear-out bag')).dy, greaterThan(tester.getTopLeft(find.text('Find a swap')).dy));
    expect(tester.getTopLeft(find.text('Your clear-out bag')).dy, lessThan(tester.getTopLeft(find.text('Your progress')).dy));
    for (final gone in ['Quick actions', 'Quick tip', 'Recent items', 'Coming up']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
  });
  _flow('Home: the demo-only Next prompt button changes the prompt', (tester) async {
    await openApp(tester);
    final all = {for (final p in [...sparks, ...facilitators, ...bagFacilitators]) p.text};
    String shown() => all.firstWhere((t) => find.text(t).evaluate().isNotEmpty);
    expect(find.text('Demo notification'), findsOneWidget);
    final before = shown();
    await tester.tap(find.text('Next prompt (just for demo)'));
    await tester.pump();
    expect(shown(), isNot(before));
  });
  _flow('Home: Find a swap opens Community on Swaps', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Find a swap'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack).first).index, MainNavigationState.communityTab);
    expect(find.textContaining('Find something new-to-you'), findsOneWidget);
  });
}
