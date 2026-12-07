import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/data/prompts.dart';

void main() {
  final days = [for (var i = 0; i < 14; i++) DateTime(2026, 12, 1).add(Duration(days: i))];

  test('with nothing in the bag, sparks and facilitators take turns', () {
    final kinds = {for (final d in days) promptFor(bagHasItems: false, bagShown: false, day: d).kind};
    expect(kinds, {PromptKind.spark, PromptKind.facilitator});
    expect(days.where((d) => promptFor(bagHasItems: false, bagShown: false, day: d).action == PromptAction.bag), isEmpty,
        reason: 'no trip prompt without a bag');
  });

  test('a bag that is not already on Home gets a facilitator about the trip', () {
    for (final d in days) {
      final p = promptFor(bagHasItems: true, bagShown: false, day: d);
      expect(p.kind, PromptKind.facilitator);
      expect(p.action, PromptAction.bag);
    }
  });

  test('when Home already shows the bag, the prompt is about something else', () {
    for (final d in days) {
      expect(promptFor(bagHasItems: true, bagShown: true, day: d).action, isNot(PromptAction.bag));
    }
  });

  test('the same prompt all day, and no figures in the wording', () {
    final morning = promptFor(bagHasItems: false, bagShown: false, day: DateTime(2026, 12, 6, 8));
    final night = promptFor(bagHasItems: false, bagShown: false, day: DateTime(2026, 12, 6, 23));
    expect(identical(morning, night), isTrue);
    for (final p in [...sparks, ...facilitators, ...bagFacilitators]) {
      expect(RegExp(r'\d').hasMatch(p.text), isFalse, reason: p.text);
    }
  });
}
