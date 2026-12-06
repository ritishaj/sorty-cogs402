import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/sort_service.dart';

/// Points, badges, clear-out goals and thrift-store coupons.
///
/// Points and badges are worked out from what the participant actually did
/// (finished items, check-ins, goals), never stored as a running total, so
/// they can't drift from the sort data. Only redemptions are stored.
/// Points only come from QR check-ins at a drop-off spot. Sorting, accepting
/// and "Done, no code" earn nothing, so points can't be farmed by tapping.
class RewardsService {
  RewardsService._();

  static const String pointsHelp =
      'For every item you drop off and check in, you get points. Clear-out goals reached with check-ins '
      'earn a bonus, and bigger goals earn a bigger bonus. Points can be used to claim rewards.';

  /// Checked in with the QR code at the drop-off spot (verified).
  static const int pointsCheckIn = 50;
  /// Bonus for reaching a clear-out goal (QR check-ins only). Bigger goals
  /// earn more per item, so a goal of 10 is worth far more than a goal of 1.
  static const Map<int, int> goalBonus = {1: 25, 3: 100, 5: 200, 10: 500};

  /// The bonus for reaching a goal of [target] things. Other sizes (older
  /// goals) get the rate of the next size down.
  static int goalPoints(int target) {
    if (target <= 0) return 0;
    if (goalBonus[target] case final p?) return p;
    final size = goalBonus.keys.where((k) => k <= target).fold(1, (a, b) => b > a ? b : a);
    final perItem = goalBonus[size]! / size;
    return ((perItem * target) / 5).round() * 5;
  }

  static int itemPoints(SortRecord r) {
    return isCheckedIn(r) ? pointsCheckIn : 0;
  }

  /// Turns the stored goal history into one goal per week, with any later
  /// changes applied: a 'changed' entry sets the new target, a 'cancelled'
  /// entry stops the goal (no bonus).
  static List<ClearOutGoal> goalsFromHistory(List history) {
    final entries = history.whereType<Map>().toList();
    DateTime? time(dynamic t) => t is Timestamp ? t.toDate() : null;
    final goals = <ClearOutGoal>[
      for (final m in entries)
        if (m['status'] != 'changed' && m['status'] != 'cancelled')
          if (ClearOutGoal.fromMap({...m, 'startedAt': m['at']}) case final g?) g,
    ];
    final edits = entries.where((m) => m['status'] == 'changed' || m['status'] == 'cancelled').toList()
      ..sort((a, b) => (time(a['at']) ?? DateTime(0)).compareTo(time(b['at']) ?? DateTime(0)));
    for (final e in edits) {
      final started = time(e['goalStartedAt']);
      if (started == null) continue;
      // Older goals saved the two timestamps a few ms apart, so allow a second.
      final i = goals.indexWhere((g) => g.status == 'accepted' && g.startedAt.difference(started).inMilliseconds.abs() < 1000);
      if (i < 0) continue;
      goals[i] = e['status'] == 'cancelled'
          ? goals[i].copyWith(status: 'cancelled')
          : goals[i].copyWith(target: (e['target'] as num?)?.toInt());
    }
    return goals;
  }

  /// Items deleted from history no longer count, so their points come off too.
  static bool isCheckedIn(SortRecord r) => r.isCompleted && !r.deleted && r.completedVia == 'qr';

  /// QR check-ins since [since] (and before [until], if given). This is what
  /// moves a goal forward.
  static int checkInsBetween(List<SortRecord> records, DateTime since, [DateTime? until]) => records.where((r) {
        final t = r.completedAt;
        return isCheckedIn(r) && t != null && !t.isBefore(since) && (until == null || t.isBefore(until));
      }).length;

  static List<GoalResult> goalResults(List<ClearOutGoal> history, List<SortRecord> records) {
    final goals = history.where((g) => g.status == 'accepted').toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return [
      for (final g in goals)
        GoalResult(g, checkInsBetween(records, g.startedAt, g.endsAt)),
    ];
  }

  static List<AchievementBadge> badges(List<SortRecord> records, List<GoalResult> goals) {
    final done = records.where((r) => r.isCompleted && !r.deleted).toList();
    bool did(String decision) => done.any((r) => r.finalDecision == decision);
    final checkInDays = <String, Set<String>>{};
    for (final r in done.where((r) => r.completedVia == 'qr' && r.completedAt != null)) {
      final d = r.completedAt!;
      checkInDays.putIfAbsent('${d.year}-${d.month}-${d.day}', () => {}).add(r.checkInLocation ?? '');
    }
    final goalsMet = goals.where((g) => g.met).length;
    return [
      AchievementBadge('first-drop', 'First drop-off', 'Finish your first item', Icons.flag_outlined, done.isNotEmpty),
      AchievementBadge('verified', 'Checked in', 'Check in with a QR code', Icons.qr_code_2, done.any((r) => r.completedVia == 'qr')),
      AchievementBadge('one-trip', 'One-trip wonder', 'Check in at 2 stops on the same day', Icons.route_outlined, checkInDays.values.any((s) => s.length >= 2)),
      AchievementBadge('goal', 'Goal getter', 'Reach a clear-out goal', Icons.emoji_events_outlined, goalsMet >= 1),
      AchievementBadge('goal-3', 'On a roll', 'Reach 3 clear-out goals', Icons.local_fire_department_outlined, goalsMet >= 3),
      AchievementBadge('clearer-10', 'Closet clearer', 'Finish 10 items', Icons.checkroom_outlined, done.length >= 10),
      AchievementBadge('reseller', 'Second life', 'Sell an item', Icons.sell_outlined, did('Resell')),
      AchievementBadge('repair', 'Fixer', 'Repair an item', Icons.build_outlined, did('Repair')),
      AchievementBadge('keeper', 'Wear it longer', 'Choose “Keep & wear it”', Icons.favorite_outline, records.any((r) => r.isKept)),
    ];
  }

  /// Sample coupons for the demo. Not redeemable at the real stores.
  static const List<Reward> rewards = [
    Reward('front-5', 'Front & Company', '\$5 off your next purchase', 150),
    Reward('mintage-15', 'Mintage Vintage', '15% off one item', 250),
    Reward('spca-10', 'BC SPCA Thrift Store', '\$10 off a \$30 purchase', 400),
    Reward('mending-free', 'Main Street Mending Co.', 'One free small repair', 500),
  ];

  static String newCouponCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    return 'DEMO-${List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join()}';
  }

  static Future<bool> redeem(String uid, Reward reward) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'redemptions': FieldValue.arrayUnion([
          {'rewardId': reward.id, 'store': reward.store, 'title': reward.title, 'points': reward.cost, 'code': newCouponCode(), 'at': Timestamp.now()},
        ]),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Error redeeming reward: $e');
      return false;
    }
  }

  /// Live points, badges, goals and coupons for one user.
  ///
  /// Can be listened to more than once: when a screen rebuilds, Flutter may
  /// recreate the widget reading it, and each listener gets its own live
  /// connection (Firestore sends the current data straight away).
  static Stream<RewardsState> watch(String uid) {
    return Stream.multi((controller) {
      List<SortRecord>? records;
      Map<String, dynamic>? user;
      void emit() {
        if (records != null && user != null) controller.add(RewardsState.from(records!, user!));
      }

      final subs = <StreamSubscription>[
        SortService.userSortRecords(uid).listen((r) {
          records = r;
          emit();
        }, onError: controller.addError),
        FirebaseFirestore.instance.collection('users').doc(uid).snapshots().listen((d) {
          user = d.data() ?? {};
          emit();
        }, onError: controller.addError),
      ];
      controller.onCancel = () {
        for (final s in subs) {
          s.cancel();
        }
      };
    });
  }
}

class AchievementBadge {
  const AchievementBadge(this.id, this.title, this.how, this.icon, this.earned);
  final String id;
  final String title;
  final String how;
  final IconData icon;
  final bool earned;
}

class Reward {
  const Reward(this.id, this.store, this.title, this.cost);
  final String id;
  final String store;
  final String title;
  final int cost;
}

class Redemption {
  const Redemption({required this.store, required this.title, required this.points, required this.code, this.at});
  final String store;
  final String title;
  final int points;
  final String code;
  final DateTime? at;
}

class GoalResult {
  const GoalResult(this.goal, this.done);
  final ClearOutGoal goal;
  final int done;
  bool get met => done >= goal.target;
  bool get running => DateTime.now().isBefore(goal.endsAt);
  int get points => met ? RewardsService.goalPoints(goal.target) : 0;
}

class RewardsState {
  RewardsState({required this.records, required this.goals, required this.redemptions});
  final List<SortRecord> records;
  final List<GoalResult> goals;
  final List<Redemption> redemptions;

  int get itemPointsTotal => records.fold(0, (n, r) => n + RewardsService.itemPoints(r));
  int get goalPointsTotal => goals.fold(0, (n, g) => n + g.points);
  int get earned => itemPointsTotal + goalPointsTotal;
  int get spent => redemptions.fold(0, (n, r) => n + r.points);
  /// Never below zero, even if the data ever disagrees with what was spent.
  int get balance => max(0, earned - spent);
  List<AchievementBadge> get badges => RewardsService.badges(records, goals);
  int get badgesEarned => badges.where((b) => b.earned).length;
  int get goalsCompleted => goals.where((g) => g.met).length;

  factory RewardsState.from(List<SortRecord> records, Map<String, dynamic> user) {
    final history = RewardsService.goalsFromHistory((user['clearOutGoalHistory'] as List?) ?? const []);
    final redemptions = ((user['redemptions'] as List?) ?? const []).whereType<Map>().map((m) => Redemption(
          store: m['store'] as String? ?? '',
          title: m['title'] as String? ?? '',
          points: (m['points'] as num?)?.toInt() ?? 0,
          code: m['code'] as String? ?? '',
          at: (m['at'] as Timestamp?)?.toDate(),
        )).toList()
      ..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
    return RewardsState(records: records, goals: RewardsService.goalResults(history, records), redemptions: redemptions);
  }
}
