import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
    );
  }
}

/// "Want to clear 5 things this week?" Saved on the user doc whether the
/// participant says yes ('accepted') or not now ('dismissed'). An accepted
/// goal can later be changed (same week, new target) or stopped ('cancelled').
class ClearOutGoal {
  const ClearOutGoal({required this.target, required this.startedAt, required this.status});
  final int target;
  final DateTime startedAt;
  final String status;

  bool get isActive => status == 'accepted' && DateTime.now().difference(startedAt).inDays < 7;
  /// A dismissed nudge stays hidden for the rest of that week. A stopped
  /// goal brings the nudge back so a new one can be picked.
  bool get hidesNudge => status != 'cancelled' && DateTime.now().difference(startedAt).inDays < 7;

  ClearOutGoal copyWith({int? target, String? status}) =>
      ClearOutGoal(target: target ?? this.target, startedAt: startedAt, status: status ?? this.status);

  static ClearOutGoal? fromMap(dynamic m) {
    if (m is! Map || m['startedAt'] is! Timestamp) return null;
    return ClearOutGoal(
      target: (m['target'] as num?)?.toInt() ?? 5,
      startedAt: (m['startedAt'] as Timestamp).toDate(),
      status: m['status'] as String? ?? 'accepted',
    );
  }
}
