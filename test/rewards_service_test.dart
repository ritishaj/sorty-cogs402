import 'package:cloud_firestore/cloud_firestore.dart';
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
  test('points only come from QR check-ins', () {
    expect(RewardsService.itemPoints(todo('a')), 0);
    expect(RewardsService.itemPoints(done('b')), 0);
    expect(RewardsService.itemPoints(done('c', via: 'qr')), RewardsService.pointsCheckIn);
  });

  test('a goal is met when enough items finish within its week', () {
    final goal = ClearOutGoal(target: 2, startedAt: DateTime(2026, 10, 29), status: 'accepted');
    final inWeek = [done('a', via: 'qr', at: DateTime(2026, 10, 30)), done('b', via: 'qr', at: DateTime(2026, 11, 2))];
    final late = [done('a', via: 'qr', at: DateTime(2026, 10, 30)), done('b', via: 'qr', at: DateTime(2026, 11, 6))];
    final selfReported = [done('a', via: 'qr', at: DateTime(2026, 10, 30)), done('b', at: DateTime(2026, 11, 2))];
    expect(RewardsService.goalResults([goal], inWeek).single.met, isTrue);
    expect(RewardsService.goalResults([goal], late).single.met, isFalse);
    expect(RewardsService.goalResults([goal], selfReported).single.met, isFalse);
  });

  test('a season goal counts check-ins for 90 days', () {
    final start = DateTime(2026, 10, 29);
    final goal = ClearOutGoal(target: 2, startedAt: start, status: 'accepted', period: ClearOutGoal.season);
    expect(goal.days, 90);
    expect(goal.periodLabel, 'this season');
    final records = [
      done('a', via: 'qr', at: start.add(const Duration(days: 20))),
      done('b', via: 'qr', at: start.add(const Duration(days: 80))),
      done('c', via: 'qr', at: start.add(const Duration(days: 95))),
    ];
    final r = RewardsService.goalResults([goal], records).single;
    expect(r.done, 2);
    expect(r.met, isTrue);
    expect(r.points, RewardsService.goalPoints(2));
    // The same check-ins don't meet a week-long goal.
    final week = ClearOutGoal(target: 2, startedAt: start, status: 'accepted');
    expect(RewardsService.goalResults([week], records).single.met, isFalse);
  });

  test('bigger goals earn a bigger bonus, and more per item', () {
    expect(ClearOutGoal.targets, [1, 3, 5, 10]);
    final bonuses = [for (final t in ClearOutGoal.targets) RewardsService.goalPoints(t)];
    expect(bonuses, [25, 100, 200, 500]);
    final perItem = [for (final t in ClearOutGoal.targets) RewardsService.goalPoints(t) / t];
    for (var i = 1; i < perItem.length; i++) {
      expect(perItem[i], greaterThan(perItem[i - 1]));
    }
    expect(RewardsService.goalPoints(1), lessThan(RewardsService.pointsCheckIn));
    expect(RewardsService.goalPoints(2), 50); // an older goal size uses the goal-of-1 rate
  });

  test('the period is saved, and older goals are a week', () {
    final at = Timestamp.fromDate(DateTime(2026, 12, 1));
    expect(ClearOutGoal.fromMap({'target': 1, 'startedAt': at, 'period': 'season'})!.isSeason, isTrue);
    expect(ClearOutGoal.fromMap({'target': 3, 'startedAt': at})!.period, ClearOutGoal.week);
    final g = ClearOutGoal(target: 3, startedAt: DateTime(2026, 12, 1), status: 'accepted', period: ClearOutGoal.season);
    expect(g.copyWith(target: 5).period, ClearOutGoal.season);
  });

  test('a dismissed nudge hides for a week, whatever period was picked', () {
    final now = DateTime.now();
    final dismissed = ClearOutGoal(target: 3, startedAt: now.subtract(const Duration(days: 8)), status: 'dismissed', period: ClearOutGoal.season);
    expect(dismissed.hidesNudge, isFalse);
    final season = ClearOutGoal(target: 3, startedAt: now.subtract(const Duration(days: 30)), status: 'accepted', period: ClearOutGoal.season);
    expect(season.isActive, isTrue);
    expect(season.hidesNudge, isTrue);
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
    // A goal of 1 earns the smaller bonus.
    expect(s.earned, RewardsService.pointsCheckIn + RewardsService.goalPoints(1));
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

  group('changing a goal', () {
    final start = DateTime(2026, 10, 29, 9);
    Map<String, dynamic> accepted(int target) => {'target': target, 'status': 'accepted', 'season': 'fall', 'at': Timestamp.fromDate(start)};

    test('a changed target replaces the old one, still one goal for the week', () {
      final goals = RewardsService.goalsFromHistory([
        accepted(10),
        {'status': 'changed', 'from': 10, 'target': 3, 'goalStartedAt': Timestamp.fromDate(start.add(const Duration(milliseconds: 4))), 'at': Timestamp.fromDate(start.add(const Duration(days: 1)))},
      ]);
      expect(goals, hasLength(1));
      expect(goals.single.target, 3);
      expect(goals.single.startedAt, start);
    });

    test('the latest change wins', () {
      final goals = RewardsService.goalsFromHistory([
        accepted(3),
        {'status': 'changed', 'target': 10, 'goalStartedAt': Timestamp.fromDate(start), 'at': Timestamp.fromDate(start.add(const Duration(days: 2)))},
        {'status': 'changed', 'target': 5, 'goalStartedAt': Timestamp.fromDate(start), 'at': Timestamp.fromDate(start.add(const Duration(days: 1)))},
      ]);
      expect(goals.single.target, 10);
    });

    test('a stopped goal earns no bonus', () {
      final goals = RewardsService.goalsFromHistory([
        accepted(1),
        {'status': 'cancelled', 'target': 1, 'goalStartedAt': Timestamp.fromDate(start), 'at': Timestamp.fromDate(start.add(const Duration(hours: 1)))},
      ]);
      expect(RewardsService.goalResults(goals, [done('a', via: 'qr', at: start.add(const Duration(days: 1)))]), isEmpty);
    });

    test('a stopped goal brings the nudge back', () {
      final g = ClearOutGoal(target: 5, startedAt: DateTime.now(), status: 'accepted');
      expect(g.hidesNudge, isTrue);
      expect(g.copyWith(status: 'cancelled').hidesNudge, isFalse);
      expect(g.copyWith(status: 'cancelled').isActive, isFalse);
    });
  });

  test('balance never goes below zero', () {
    final s = RewardsState(
      records: const [],
      goals: const [],
      redemptions: const [Redemption(store: 'X', title: 'Y', points: 150, code: 'DEMO-AAAAAA')],
    );
    expect(s.balance, 0);
  });

  test('finished items deleted from history lose their points', () {
    final kept = SortRecord(id: 'a', userId: 'u', recommendation: 'Donate', status: 'completed', conditionScore: 3, completedVia: 'qr', deleted: true);
    expect(RewardsService.itemPoints(kept), 0);
  });
}
