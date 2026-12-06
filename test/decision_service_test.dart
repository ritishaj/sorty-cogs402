import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/services/decision_service.dart';

ManualInputData damage(Map<String, int?> levels,
    {bool? tearsMoreThan2, bool? tearsSizeMoreThan3, bool? seamOver5}) {
  return ManualInputData(
    damage: levels.isNotEmpty,
    damageType: levels.keys.toList(),
    stainDamageLevel: levels['Stain'],
    textDamageLevel: levels['Damaged Text'],
    shrinkageDamageLevel: levels['Shrinkage'],
    fadedColourDamageLevel: levels['Faded Colour'],
    pillinglevel: levels['Pilling'],
    tearsMoreThan2: tearsMoreThan2,
    tearsSizeMoreThan3: tearsSizeMoreThan3,
    seamBreakageSizeMoreThan5: seamOver5,
  );
}

void main() {
  final noDamage = ManualInputData(damage: false, damageType: const []);

  group('no damage', () {
    test('known higher-priced brand is resold with a price range', () {
      final r = DecisionService.decide(noDamage, brand: 'Patagonia');
      expect(r.decision, 'Resell');
      expect(r.conditionScore, 5);
      expect(r.hasResaleRange, isTrue);
      expect(r.resaleLow, lessThan(r.resaleHigh));
    });

    test('brand matching ignores case and spaces', () {
      expect(DecisionService.decide(noDamage, brand: '  LEVI\'S ').decision, 'Resell');
    });

    test('fast fashion or unknown brand is donated', () {
      expect(DecisionService.decide(noDamage, brand: 'H&M').decision, 'Donate');
      expect(DecisionService.decide(noDamage).decision, 'Donate');
      expect(DecisionService.decide(noDamage, brand: 'Some Local Label').decision, 'Donate');
    });
  });

  group('stain / faded colour / damaged text', () {
    test('minor stain on a valuable item is resold', () {
      final r = DecisionService.decide(damage({'Stain': 4}), brand: 'Aritzia');
      expect(r.decision, 'Resell');
      expect(r.conditionScore, 4);
    });

    test('minor stain on a cheap item is donated', () {
      expect(DecisionService.decide(damage({'Stain': 4}), brand: 'Shein').decision, 'Donate');
    });

    test('moderate faded colour is donated', () {
      final r = DecisionService.decide(damage({'Faded Colour': 3}));
      expect(r.decision, 'Donate');
      expect(r.conditionScore, 3);
    });

    test('significant or severe damaged text is recycled', () {
      expect(DecisionService.decide(damage({'Damaged Text': 2})).decision, 'Recycle');
      expect(DecisionService.decide(damage({'Damaged Text': 1})).conditionScore, 1);
    });
  });

  test('shrinkage is donated', () {
    final r = DecisionService.decide(damage({'Shrinkage': 3}));
    expect(r.decision, 'Donate');
    expect(r.conditionScore, 3);
  });

  test('severe shrinkage is recycled', () {
    expect(DecisionService.decide(damage({'Shrinkage': 1})).decision, 'Recycle');
  });

  group('tears', () {
    test('one or two small tears are repaired', () {
      final r = DecisionService.decide(damage({'Tear': null}, tearsMoreThan2: false, tearsSizeMoreThan3: false));
      expect(r.decision, 'Repair');
      expect(r.conditionScore, 3);
    });

    test('large tears are recycled', () {
      final r = DecisionService.decide(damage({'Tear': null}, tearsMoreThan2: false, tearsSizeMoreThan3: true));
      expect(r.decision, 'Recycle');
      expect(r.conditionScore, 2);
    });

    test('more than two tears are recycled at score 1', () {
      final r = DecisionService.decide(damage({'Tear': null}, tearsMoreThan2: true));
      expect(r.decision, 'Recycle');
      expect(r.conditionScore, 1);
    });
  });

  test('missing button is repaired', () {
    expect(DecisionService.decide(damage({'Missing Button': null})).decision, 'Repair');
  });

  test('seam breakage depends on length', () {
    expect(DecisionService.decide(damage({'Seam Breakage': null}, seamOver5: false)).decision, 'Repair');
    expect(DecisionService.decide(damage({'Seam Breakage': null}, seamOver5: true)).decision, 'Recycle');
  });

  test('pilling: heavy is recycled, lighter is repaired', () {
    expect(DecisionService.decide(damage({'Pilling': 1})).decision, 'Recycle');
    expect(DecisionService.decide(damage({'Pilling': 2})).decision, 'Repair');
    expect(DecisionService.decide(damage({'Pilling': 3})).decision, 'Repair');
  });

  group('mixed damage', () {
    test('worst damage wins', () {
      final r = DecisionService.decide(damage({'Missing Button': null, 'Pilling': 1}));
      expect(r.decision, 'Recycle');
      expect(r.conditionScore, 1);
    });

    test('one unrepairable plus one repairable type is donated', () {
      final r = DecisionService.decide(damage({'Stain': 3, 'Missing Button': null}));
      expect(r.decision, 'Donate');
    });

    test('severe damage mixed with a small fix is never donated', () {
      expect(DecisionService.decide(damage({'Stain': 1, 'Missing Button': null})).decision, 'Recycle');
      expect(DecisionService.decide(damage({'Stain': 4, 'Tear': null}, tearsMoreThan2: true)).decision, 'Recycle');
      expect(DecisionService.decide(damage({'Shrinkage': 1, 'Missing Button': null})).decision, 'Recycle');
    });

    test('three or more types mixing both kinds are recycled', () {
      final r = DecisionService.decide(damage({'Stain': 4, 'Missing Button': null, 'Pilling': 3}));
      expect(r.decision, 'Recycle');
    });
  });

  test('condition labels', () {
    expect(DecisionService.conditionLabel(5), 'Excellent');
    expect(DecisionService.conditionLabel(4), 'Very good');
    expect(DecisionService.conditionLabel(1), 'Poor');
  });

  group('reasons', () {
    test('every recommendation comes with a reason', () {
      final inputs = [
        noDamage,
        damage({'Stain': 1}),
        damage({'Shrinkage': 2}),
        damage({'Tear': null}),
        damage({'Missing Button': null}),
        damage({'Pilling': 3}),
        damage({'Stain': 2, 'Tear': null}),
        damage({'Stain': 2, 'Tear': null, 'Pilling': 2}),
      ];
      for (final input in inputs) {
        expect(DecisionService.decide(input, brand: 'Zara').reason, isNotEmpty);
      }
    });

    test('resell reason names the brand and gives one headline price', () {
      final r = DecisionService.decide(noDamage, brand: 'Patagonia');
      expect(r.reason, contains('Patagonia'));
      expect(r.resaleEstimate, inInclusiveRange(r.resaleLow, r.resaleHigh));
      expect(r.resaleEstimate % 5, 0);
    });
  });

  group('brands', () {
    test('typed names and spellings find the same brand', () {
      expect(DecisionService.knownBrand('levis'), 'Levi’s');
      expect(DecisionService.knownBrand("Levi's"), 'Levi’s');
      expect(DecisionService.knownBrand('  patagonia '), 'Patagonia');
      expect(DecisionService.knownBrand('My Local Label'), isNull);
    });

    test('suggestions start with what is typed', () {
      expect(DecisionService.brandSuggestions('pat').first, 'Patagonia');
      expect(DecisionService.brandSuggestions('face'), contains('The North Face'));
      expect(DecisionService.brandSuggestions(''), isEmpty);
      expect(DecisionService.brandSuggestions('zzqx'), isEmpty);
    });

    test('an unknown brand is kept and priced like no brand', () {
      expect(DecisionService.estimateOriginalPrice('My Local Label'), DecisionService.resellThreshold);
      expect(DecisionService.estimateOriginalPrice('canada goose'), 300);
    });
  });
}
