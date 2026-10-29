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
    );
  }
}
