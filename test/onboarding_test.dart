// Onboarding (wireframes 13–15): shown once after sign-up, and step 3 sets
// how often Home prompts a clear-out.
// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/welcome/onboarding.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/widgets/nudge_frequency_sheet.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  tearDown(() => AuthService.justSignedUp = false);

  group('NudgeFrequency', () {
    test('the next season starts on the first of Mar, Jun, Aug, Oct or Dec', () {
      expect(NudgeFrequency.nextSeasonStart(DateTime(2026, 1, 15)), DateTime(2026, 3));
      expect(NudgeFrequency.nextSeasonStart(DateTime(2026, 3, 1)), DateTime(2026, 6));
      expect(NudgeFrequency.nextSeasonStart(DateTime(2026, 7, 4)), DateTime(2026, 8));
      expect(NudgeFrequency.nextSeasonStart(DateTime(2026, 11, 30)), DateTime(2026, 12));
      expect(NudgeFrequency.nextSeasonStart(DateTime(2026, 12, 4)), DateTime(2027, 3));
    });

    test('monthly and quarterly wait 30 and 91 days', () {
      final from = DateTime(2026, 5, 1);
      expect(NudgeFrequency.nextAfter(NudgeFrequency.monthly, from), from.add(const Duration(days: 30)));
      expect(NudgeFrequency.nextAfter(NudgeFrequency.quarterly, from), from.add(const Duration(days: 91)));
      expect(NudgeFrequency.nextAfter(NudgeFrequency.seasonal, from), DateTime(2026, 6));
    });
  });

  group('ClearOutGoal.hidesNudgeFor', () {
    final start = DateTime(2026, 5, 1);
    ClearOutGoal goal(String status, {String period = ClearOutGoal.week}) =>
        ClearOutGoal(target: 3, startedAt: start, status: status, period: period);

    test('“Not now” keeps the prompt away until the next month, not just a week', () {
      final g = goal('dismissed');
      expect(g.hidesNudgeFor(NudgeFrequency.monthly, now: start.add(const Duration(days: 20))), isTrue);
      expect(g.hidesNudgeFor(NudgeFrequency.monthly, now: start.add(const Duration(days: 31))), isFalse);
      expect(g.hidesNudgeFor(NudgeFrequency.seasonal, now: DateTime(2026, 5, 30)), isTrue);
      expect(g.hidesNudgeFor(NudgeFrequency.seasonal, now: DateTime(2026, 6, 2)), isFalse);
    });

    test('an accepted season goal hides it at least until the goal ends', () {
      final g = goal('accepted', period: ClearOutGoal.season);
      expect(g.hidesNudgeFor(NudgeFrequency.monthly, now: start.add(const Duration(days: 60))), isTrue);
      expect(g.hidesNudgeFor(NudgeFrequency.monthly, now: start.add(const Duration(days: 95))), isFalse);
    });

    test('off always hides it, a stopped goal brings it back', () {
      expect(goal('dismissed').hidesNudgeFor(NudgeFrequency.off, now: DateTime(2030)), isTrue);
      expect(goal('cancelled').hidesNudgeFor(NudgeFrequency.monthly, now: start), isFalse);
    });

    test('no saved choice keeps the old 7-day rule', () {
      final g = ClearOutGoal(target: 3, startedAt: DateTime.now(), status: 'dismissed');
      expect(g.hidesNudgeFor(null), g.hidesNudge);
    });
  });

  group('the onboarding screen', () {
    flowTest('Next walks the three steps, and Start sorting returns the chosen frequency', (tester) async {
      OnboardingResult? result;
      await tester.pumpWidget(MaterialApp(home: OnboardingScreen(onDone: (r) => result = r)));
      expect(find.bySemanticsLabel(RegExp(r'^Step 1 of 3')), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp(r'^Step 2 of 3')), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Make it yours.'), findsOneWidget);
      expect(find.text(NudgeFrequency.describe(NudgeFrequency.seasonal)), findsOneWidget, reason: 'seasonal by default');
      await tester.tap(find.text('Monthly'));
      await tester.pump();
      expect(find.text('Once a month'), findsOneWidget);
      await tester.tap(find.text('Start sorting'));
      await tester.pump();
      expect(result?.frequency, NudgeFrequency.monthly);
      expect(result?.startSorting, isTrue);
    });

    flowTest('Skip finishes straight away and keeps the default', (tester) async {
      final results = <OnboardingResult>[];
      await tester.pumpWidget(MaterialApp(home: OnboardingScreen(onDone: results.add)));
      await tester.tap(find.text('Skip'));
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(results, hasLength(1), reason: 'only finishes once');
      expect(results.single.frequency, isNull);
      expect(results.single.startSorting, isFalse);
    });
  });

  group('first run', () {
    flowTest('a new account sees onboarding before the tabs, then lands on Home', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home:
            MainNavigation(key: MainNavigation.navigationKey, user: AppUser(uid: 'test', email: 'test@example.com', needsOnboarding: true)),
      ));
      await tester.pump();
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('Your progress'), findsNothing);
      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(MainNavigation.navigationKey.currentState!.currentUser.needsOnboarding, isFalse);
    });

    flowTest('someone who already finished goes straight to the tabs', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: MainNavigation(key: MainNavigation.navigationKey, user: AppUser(uid: 'test', email: 'test@example.com')),
      ));
      await tester.pump();
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    for (final (frequency, shows) in [(NudgeFrequency.seasonal, true), (NudgeFrequency.off, false)]) {
      flowTest('reminders ${NudgeFrequency.label(frequency)}: Home ${shows ? 'shows' : 'has no'} clear-out prompt', (tester) async {
        await tester.pumpWidget(MaterialApp(
          home: MainNavigation(
            key: MainNavigation.navigationKey,
            user: AppUser(uid: 'test', email: 'test@example.com', nudgeFrequency: frequency),
          ),
        ));
        await tester.pump();
        expect(find.text('This season'), shows ? findsOneWidget : findsNothing);
        expect(find.text('Your progress'), findsOneWidget, reason: 'the rest of Home is still there');
      });
    }
  });

  flowTest('the reminders sheet saves the picked frequency', (tester) async {
    String? picked = 'unset';
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await NudgeFrequencySheet.show(context, current: NudgeFrequency.quarterly),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Once every 3 months'), findsOneWidget);
    await tester.tap(find.text('Off'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(picked, NudgeFrequency.off);
  });
}
