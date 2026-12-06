import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sorty/models/reminder_prefs.dart';

const Object _keep = Object();

class AppUser {
  AppUser({
    required this.uid,
    required this.email,
    this.name,
    this.pfp,
    this.profileImageUrl,
    this.sids,
    this.updatedAt,
    this.profileType,
    this.location,
    this.wishlist = const [],
    this.clearOutGoal,
    this.nudgeFrequency,
    this.needsOnboarding = false,
    this.seenTutorial = true,
    this.reminders = const ReminderPrefs(),
  });

  final String uid;
  final String email;
  final String? name;
  final XFile? pfp;  // Local file before upload
  final String? profileImageUrl;  // Firebase Storage URL after upload
  final List<String>? sids;
  final DateTime? updatedAt;
  /// 'Individual', 'Thrift / consignment shop', 'Repair service', 'Recycler' or 'Community group / shelter'.
  final String? profileType;
  final String? location;
  /// Item types this user or organization is looking for, e.g. 'Jacket / Coat'.
  final List<String> wishlist;
  /// Weekly clear-out goal from the seasonal nudge.
  final ClearOutGoal? clearOutGoal;
  /// How often the clear-out prompt shows on Home: one of [NudgeFrequency.all].
  /// Null for accounts from before onboarding asked, which keep the old rule.
  final String? nudgeFrequency;
  /// A new account that hasn't seen the 3-step onboarding yet.
  final bool needsOnboarding;
  /// Has seen the 3-step "How Sorty works" tutorial (shown once, on first open).
  final bool seenTutorial;
  /// How and what about to remind them (Settings > Reminders).
  final ReminderPrefs reminders;

  /// A copy with the onboarding answers changed.
  AppUser copyWith({Object? nudgeFrequency = _keep, bool? needsOnboarding, bool? seenTutorial, ReminderPrefs? reminders}) => AppUser(
        uid: uid,
        email: email,
        name: name,
        pfp: pfp,
        profileImageUrl: profileImageUrl,
        sids: sids,
        updatedAt: updatedAt,
        profileType: profileType,
        location: location,
        wishlist: wishlist,
        clearOutGoal: clearOutGoal,
        nudgeFrequency: identical(nudgeFrequency, _keep) ? this.nudgeFrequency : nudgeFrequency as String?,
        needsOnboarding: needsOnboarding ?? this.needsOnboarding,
        seenTutorial: seenTutorial ?? this.seenTutorial,
        reminders: reminders ?? this.reminders,
      );

  bool get isOrganization => profileType != null && profileType != 'Individual';

  // Create AppUser from Firestore data
  factory AppUser.fromFirestore(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? '',
      name: data['name'],
      profileImageUrl: data['profileImageUrl'],
      sids: data['sids'] != null
          ? List<String>.from(data['sids'])
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      profileType: data['profileType'],
      location: data['location'],
      wishlist: data['wishlist'] != null ? List<String>.from(data['wishlist']) : const [],
      clearOutGoal: ClearOutGoal.fromMap(data['clearOutGoal']),
      nudgeFrequency: NudgeFrequency.all.contains(data['nudgeFrequency']) ? data['nudgeFrequency'] as String : null,
      needsOnboarding: data['needsOnboarding'] == true,
      seenTutorial: data['tutorialSeenAt'] != null,
      reminders: ReminderPrefs.fromMap(data['reminders'], accountEmail: data['email'] as String?),
    );
  }
}

/// "Want to clear 5 things this week?" (or this season) Saved on the user doc whether the
/// participant says yes ('accepted') or not now ('dismissed'). An accepted
/// goal can later be changed (same week, new target) or stopped ('cancelled').
class ClearOutGoal {
  const ClearOutGoal({required this.target, required this.startedAt, required this.status, this.period = week});
  final int target;
  final DateTime startedAt;
  final String status;

  /// How long the goal runs: [week] (7 days) or [season] (90 days).
  final String period;

  static const String week = 'week';
  static const String season = 'season';
  static const List<int> targets = [1, 3, 5, 10];

  bool get isSeason => period == season;
  int get days => isSeason ? 90 : 7;
  DateTime get endsAt => startedAt.add(Duration(days: days));

  /// "this week" or "this season", for sentences.
  String get periodLabel => isSeason ? 'this season' : 'this week';

  bool get isActive => status == 'accepted' && DateTime.now().isBefore(endsAt);
  /// A dismissed nudge shrinks to a "Set a goal" card for the rest of that
  /// week. A stopped goal brings the full nudge back.
  bool get hidesNudge => status != 'cancelled' && DateTime.now().isBefore(status == 'dismissed' ? startedAt.add(const Duration(days: 7)) : endsAt);

  /// [hidesNudge] for someone who chose how often to be nudged in onboarding
  /// or Settings. After they answer, the prompt stays away until the next
  /// month, quarter or season (and at least until an accepted goal ends).
  /// A stopped goal still brings it back. Null keeps the old 7-day rule.
  bool hidesNudgeFor(String? frequency, {DateTime? now}) {
    if (frequency == null) return hidesNudge;
    if (frequency == NudgeFrequency.off) return true;
    if (status == 'cancelled') return false;
    var until = NudgeFrequency.nextAfter(frequency, startedAt);
    if (status == 'accepted' && endsAt.isAfter(until)) until = endsAt;
    return (now ?? DateTime.now()).isBefore(until);
  }

  ClearOutGoal copyWith({int? target, String? status}) =>
      ClearOutGoal(target: target ?? this.target, startedAt: startedAt, status: status ?? this.status, period: period);

  static ClearOutGoal? fromMap(dynamic m) {
    if (m is! Map || m['startedAt'] is! Timestamp) return null;
    return ClearOutGoal(
      target: (m['target'] as num?)?.toInt() ?? 5,
      startedAt: (m['startedAt'] as Timestamp).toDate(),
      status: m['status'] as String? ?? 'accepted',
      period: m['period'] == season ? season : week,
    );
  }
}

/// How often Sorty prompts a clear-out on Home (onboarding step 3 and
/// Settings). Participants wanted seasonal or quarterly, not weekly
/// (wireframe notes: P6, P7, P8). Phone notifications can use it later.
class NudgeFrequency {
  NudgeFrequency._();

  static const String seasonal = 'seasonal';
  static const String quarterly = 'quarterly';
  static const String monthly = 'monthly';
  static const String off = 'off';
  static const List<String> all = [seasonal, quarterly, monthly, off];

  static String label(String f) => switch (f) {
        seasonal => 'Seasonal',
        quarterly => 'Quarterly',
        monthly => 'Monthly',
        _ => 'Off',
      };

  static String describe(String f) => switch (f) {
        seasonal => 'Once a season, when it changes',
        quarterly => 'Once every 3 months',
        monthly => 'Once a month',
        _ => 'No clear-out prompt on Home',
      };

  /// When the prompt may show again after an answer at [from].
  static DateTime nextAfter(String f, DateTime from) => switch (f) {
        monthly => from.add(const Duration(days: 30)),
        quarterly => from.add(const Duration(days: 91)),
        _ => nextSeasonStart(from),
      };

  /// The first day of the next season, matching the Home prompt's seasons:
  /// spring from March, summer from June, moving season from August, fall
  /// from October and the new-year season from December.
  static DateTime nextSeasonStart(DateTime d) {
    for (final m in const [3, 6, 8, 10, 12]) {
      if (m > d.month) return DateTime(d.year, m);
    }
    return DateTime(d.year + 1, 3);
  }
}
