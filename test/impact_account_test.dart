// The impact page and its wording, sign-in help, and upload filenames.
// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/welcome/sign_in.dart';
import 'package:sorty/screens/welcome/sign_up.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/storage_service.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Impact page', () {
    flowTest('shows totals above the breakdown and explains them', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StatsScreen()));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('In everyday terms')).dy, lessThan(tester.getTopLeft(find.text('Breakdown')).dy));
      expect(find.text('How we calculate this'), findsOneWidget);
      expect(find.text(ImpactService.assumptionText), findsOneWidget);
    });

    flowTest('no longer makes the unsourced emissions claim', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StatsScreen()));
      await tester.pumpAndSettle();
      expect(screenText(tester), isNot(contains('10%')));
    });

    test('the written example matches the real calculation', () {
      final litres = ImpactService.forItem('Top / T-shirt', 'Donate').waterLitres * 2;
      expect(ImpactEstimate.litres(litres), '672');
      expect(ImpactService.howCalculated, contains('672 L'));
      expect(ImpactService.howCalculated, contains('5.25'));
    });

    test('only re-use estimates mention the re-use assumption', () {
      for (final d in ['Resell', 'Donate', 'Repair']) {
        expect(ImpactService.estimateNote(d), contains('used again'));
      }
      expect(ImpactService.estimateNote('Recycle'), isNot(contains('used again')));
      expect(ImpactService.estimateNote('Recycle'), contains('not independently checked'));
    });
  });

  group('Sign-in and sign-up', () {
    for (final (name, form) in [('sign-in', const SignInForm()), ('sign-up', const SignUpForm())]) {
      flowTest('$name: the password can be shown and hidden', (tester) async {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: form)));
        List<bool> hidden() => tester.widgetList<EditableText>(find.byType(EditableText)).map((e) => e.obscureText).toList();
        expect(hidden(), [false, true]);
        await tester.tap(find.byTooltip('Show password'));
        await tester.pump();
        expect(hidden(), [false, false]);
        await tester.tap(find.byTooltip('Hide password'));
        await tester.pump();
        expect(hidden(), [false, true]);
      });
    }

    test('only wrong details are reported as wrong details', () {
      for (final code in ['invalid-credential', 'wrong-password', 'user-not-found', 'invalid-email']) {
        expect(AuthService.signInErrorMessage(code), 'Incorrect login credentials.', reason: code);
      }
      expect(AuthService.signInErrorMessage('network-request-failed'), contains('internet'));
      expect(AuthService.signInErrorMessage('too-many-requests'), contains('Too many'));
      expect(AuthService.signInErrorMessage('user-disabled'), contains('turned off'));
      expect(AuthService.signInErrorMessage('something-new'), isNot(contains('Incorrect')));
    });
  });

  test('every compressed photo gets its own temporary file', () {
    final paths = {for (var i = 0; i < 100; i++) StorageService.temporaryImagePath('/tmp/x')};
    expect(paths.length, 100);
    expect(paths.first, allOf(startsWith('/tmp/x/'), endsWith('.jpg')));
  });
}
