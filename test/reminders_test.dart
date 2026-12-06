import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/reminder_prefs.dart';
import 'package:sorty/screens/settings/reminders_screen.dart';

void main() {
  test('saved and read back, with the account email as the default address', () {
    const prefs = ReminderPrefs(phone: true, phoneNumber: '604 555 0100', email: true, emailAddress: 'a@b.co', topics: {ReminderPrefs.swaps});
    final back = ReminderPrefs.fromMap(prefs.toMap());
    expect(back.phone, isTrue);
    expect(back.phoneNumber, '604 555 0100');
    expect(back.topics, {ReminderPrefs.swaps});
    expect(ReminderPrefs.fromMap(null, accountEmail: 'me@x.com').emailAddress, 'me@x.com');
    expect(prefs.summary('Monthly'), 'Monthly · in the app, by text and by email');
  });

  testWidgets('turning on text needs a phone number before it saves', (tester) async {
    Object? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RemindersScreen(frequency: NudgeFrequency.seasonal, prefs: ReminderPrefs())),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Text message to my phone'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Save'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a phone number with area code'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '604 555 0100');
    await tester.scrollUntilVisible(find.text('Save'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = result as ({String frequency, ReminderPrefs prefs});
    expect(saved.prefs.phone, isTrue);
    expect(saved.prefs.phoneNumber, '604 555 0100');
  });
}
