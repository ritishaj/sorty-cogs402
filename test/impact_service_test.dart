import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/impact_service.dart';

void main() {
  test('WRAP re-use factors: 21 t CO2e and 6,399 m3 water per 4 t donated', () {
    expect(ImpactService.co2PerKgReused, closeTo(5.25, 1e-9));
    expect(ImpactService.waterLitresPerKgReused, closeTo(1599.75, 1e-9));
  });

  test('donated sweater uses the IMPRO-Textiles jumper weight', () {
    final i = ImpactService.forItem('Sweater', 'Donate');
    expect(i.kgDiverted, 0.575);
    expect(i.co2Kg, closeTo(0.575 * 5.25, 1e-9));
    expect(i.waterLitres, closeTo(0.575 * 1599.75, 1e-9));
  });

  test('recycled items count weight only', () {
    final i = ImpactService.forItem('Top / T-shirt', 'Recycle');
    expect(i.kgDiverted, 0.210);
    expect(i.co2Kg, 0);
    expect(i.waterLitres, 0);
  });

  test('uncovered item types fall back to 0.5 kg and are flagged', () {
    expect(ImpactService.weightKg('Shoes'), 0.5);
    expect(ImpactService.isCitedWeight('Shoes'), isFalse);
    expect(ImpactService.isCitedWeight('Pants / Jeans'), isTrue);
  });

  test('totals add up', () {
    final t = ImpactService.total([
      (itemType: 'Pants / Jeans', decision: 'Resell'),
      (itemType: 'Top / T-shirt', decision: 'Recycle'),
    ]);
    expect(t.kgDiverted, closeTo(0.778, 1e-9));
    expect(t.co2Kg, closeTo(0.568 * 5.25, 1e-9));
  });

  test('only completed items count, using the option the participant chose', () {
    SortRecord rec(String status, {String? chosen}) => SortRecord(
          id: status, userId: 'u', recommendation: 'Recycle', status: status,
          conditionScore: 3, itemType: 'Sweater', chosenDecision: chosen);
    final records = [rec('completed', chosen: 'Repair'), rec('accepted'), rec('rejected'), rec('suggested')];
    final done = ImpactService.completed(records);
    expect(done.kgDiverted, 0.575);
    expect(done.co2Kg, closeTo(0.575 * 5.25, 1e-9)); // chose Repair, so re-use factor applies
    expect(ImpactService.pending(records).co2Kg, 0); // the to-do item was recommended Recycle
  });

  test('done labels match the option', () {
    expect(ImpactService.doneLabel('Donate'), 'I dropped it off');
    expect(ImpactService.doneLabel('Resell'), 'I sold it');
    expect(ImpactService.doneLabel('Repair'), 'I repaired it');
    expect(ImpactService.doneLabel('Donate', offered: true), 'I handed it over');
  });
}
