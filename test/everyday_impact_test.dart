import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/everyday_impact.dart';
import 'package:sorty/services/impact_service.dart';

SortRecord finished(String id, String decision, {String type = 'Sweater', int low = 0, int high = 0, bool deleted = false}) => SortRecord(
      id: id,
      userId: 'u',
      recommendation: decision,
      status: 'completed',
      conditionScore: 4,
      itemType: type,
      resaleLow: low,
      resaleHigh: high,
      deleted: deleted,
    );

void main() {
  test('leads with things: pieces, hangers and resale money', () {
    final e = EverydayImpact([
      finished('a', 'Donate'),
      finished('b', 'Resell', low: 20, high: 30),
      finished('c', 'Recycle', type: 'Top / T-shirt'),
      finished('d', 'Donate', deleted: true),
    ]);
    expect(e.finished, 3);
    expect(e.secondLives, 2); // recycled doesn't count as a second life
    expect(e.hangers, 3);
    expect(e.resaleDollars, 25);
  });

  test('one everyday headline, with showers for water', () {
    final e = EverydayImpact([finished('a', 'Donate')]);
    final showers = (ImpactService.forItem('Sweater', 'Donate').waterLitres / ImpactService.litresPerShower).round();
    expect(e.headline, 'You saved the water for $showers showers.');
  });

  test('recycling only: headline uses weight in jeans or T-shirts', () {
    expect(EverydayImpact([finished('a', 'Recycle', type: 'Top / T-shirt')]).headline,
        'You kept about the weight of a T-shirt out of landfill.');
    expect(EverydayImpact.weightFor(1.2), 'about the weight of 2 pairs of jeans');
  });

  test('CO₂ as a car trip at 0.25 kg per km', () {
    expect(EverydayImpact.driveFor(3), '12 km');
  });

  test('milestones: progress towards the next round number', () {
    final three = EverydayImpact([for (var i = 0; i < 3; i++) finished('$i', 'Donate')]);
    expect(three.nextMilestone, 5);
    expect(three.progress, 0);
    expect(three.milestoneText, '2 more items to reach 5');
    final four = EverydayImpact([for (var i = 0; i < 4; i++) finished('$i', 'Donate')]);
    expect(four.progress, 0.5);
  });
}
