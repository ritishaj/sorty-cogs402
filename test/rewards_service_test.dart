import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/rewards_service.dart';

SortRecord done(String id, {String via = 'self-report', DateTime? at, String decision = 'Donate', String? place}) => SortRecord(
      id: id,
      userId: 'u',
      recommendation: decision,
      status: 'completed',
      conditionScore: 3,
      completedAt: at ?? DateTime(2026, 10, 30),
      completedVia: via,
      checkInLocation: place,
    );

SortRecord todo(String id) => SortRecord(id: id, userId: 'u', recommendation: 'Donate', status: 'accepted', conditionScore: 3);

void main() {
  test('points only come from finished items; QR check-ins earn more', () {
    expect(RewardsService.itemPoints(todo('a')), 0);
    expect(RewardsService.itemPoints(done('b')), RewardsService.pointsSelfReport);
    expect(RewardsService.itemPoints(done('c', via: 'qr')), RewardsService.pointsCheckIn);
  });

  test('a goal is met when enough items finish within its week', () {
    final goal = ClearOutGoal(target: 2, startedAt: DateTime(2026, 10, 29), status: 'accepted');
    final inWeek = [done('a', at: DateTime(2026, 10, 30)), done('b', at: DateTime(2026, 11, 2))];
    final late = [done('a', at: DateTime(2026, 10, 30)), done('b', at: DateTime(2026, 11, 6))];
    expect(RewardsService.goalResults([goal], inWeek).single.met, isTrue);
    expect(RewardsService.goalResults([goal], late).single.met, isFalse);
  });

  test('dismissed nudges are not counted as goals', () {
    final dismissed = ClearOutGoal(target: 5, startedAt: DateTime(2026, 10, 29), status: 'dismissed');
    expect(RewardsService.goalResults([dismissed], const []), isEmpty);
  });

  test('balance = item points + goal bonus - coupons', () {
    final goal = ClearOutGoal(target: 1, startedAt: DateTime(2026, 10, 29), status: 'accepted');
    final records = [done('a', via: 'qr')];
    final s = RewardsState(
      records: records,
      goals: RewardsService.goalResults([goal], records),
      redemptions: const [Redemption(store: 'X', title: 'Y', points: 30, code: 'DEMO-AAAAAA')],
    );
    expect(s.earned, RewardsService.pointsCheckIn + RewardsService.pointsGoal);
    expect(s.balance, s.earned - 30);
  });

  test('badges unlock from what was done', () {
    final day = DateTime(2026, 10, 30, 12);
    final records = [
      done('a', via: 'qr', at: day, place: 'FabCycle'),
      done('b', via: 'qr', at: day, place: 'Value Village Vancouver', decision: 'Repair'),
    ];
    final earned = RewardsService.badges(records, const []).where((b) => b.earned).map((b) => b.id).toSet();
    expect(earned, containsAll(['first-drop', 'verified', 'one-trip', 'repair']));
    expect(earned, isNot(contains('goal')));
  });

  test('coupon codes look like DEMO-XXXXXX', () {
    expect(RewardsService.newCouponCode(), matches(RegExp(r'^DEMO-[A-Z2-9]{6}$')));
  });
}
