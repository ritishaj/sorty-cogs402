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
const _tabMarkers = ['Ready to sort your clothes?', 'Sort your clothes', 'My closet', 'Community', 'Profile'];
const _tabNames = ['Home', 'Sort', 'My closet', 'Community', 'Profile'];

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

  _flow('Home: the impact card opens Your impact', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Your impact'));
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

  _flow('Home with an empty bag offers the shortcuts and no bag card', (tester) async {
    await openApp(tester);
    for (final s in ['Map', 'My closet', 'My bag', 'Rewards']) {
      expect(find.bySemanticsLabel(s), findsWidgets, reason: s);
    }
    expect(find.text('My clear-out bag'), findsNothing);
    expect(find.text('Recent items'), findsOneWidget);
  });

  _flow('Home: the My closet shortcut opens the My closet tab', (tester) async {
    await openApp(tester);
    await tester.tap(find.bySemanticsLabel('My closet').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, MainNavigationState.closetTab);
  });

  _flow('Home: tapping the tip shows another', (tester) async {
    await openApp(tester);
    final i = careTips.indexWhere((t) => find.text(t).evaluate().isNotEmpty);
    final next = careTips[(i + 1) % careTips.length];
    expect(find.text(next), findsNothing);
    await tester.tap(find.text('Quick tip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(next), findsOneWidget);
  });
}
