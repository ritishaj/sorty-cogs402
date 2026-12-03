import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// What other people see about someone who lists items. Only made if they
/// turn it on in Profile; never their email or location.
class PublicProfile {
  const PublicProfile({required this.uid, required this.name, this.photoUrl, this.profileType, this.about, this.since});

  final String uid;
  final String name;
  final String? photoUrl;
  final String? profileType;
  final String? about;
  final DateTime? since;

  static const int maxName = 40;
  static const int maxAbout = 160;

  /// The name to show for a lister with no public profile.
  static const String anonymous = 'A Sorty member';

  /// "Alex Chen" → "Alex". Full names stay private unless typed in.
  static String firstName(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    return parts.first;
  }

  factory PublicProfile.fromMap(String uid, Map<String, dynamic> d) => PublicProfile(
        uid: uid,
        name: d['name'] as String? ?? anonymous,
        photoUrl: d['photoUrl'] as String?,
        profileType: d['profileType'] as String?,
        about: d['about'] as String?,
        since: (d['createdAt'] as Timestamp?)?.toDate(),
      );
}

/// Public profiles in `profiles/{uid}`: anyone signed in can read one; only
/// its owner can make, change or remove it.
class ProfileService {
  const ProfileService();

  static CollectionReference get _profiles => FirebaseFirestore.instance.collection('profiles');

  /// Someone's public profile, or null if they haven't made one.
  Future<PublicProfile?> get(String uid) async {
    try {
      final snap = await _profiles.doc(uid).get();
      final d = snap.data() as Map<String, dynamic>?;
      return d == null ? null : PublicProfile.fromMap(uid, d);
    } catch (e) {
      debugPrint('Error reading profile: $e');
      return null;
    }
  }

  Future<bool> publish(PublicProfile p) async {
    try {
      final ref = _profiles.doc(p.uid);
      final existing = await ref.get();
      // Merged, so createdAt stays; cleared fields are removed.
      await ref.set({
        'name': p.name,
        'photoUrl': p.photoUrl?.isNotEmpty == true ? p.photoUrl : FieldValue.delete(),
        'profileType': p.profileType ?? FieldValue.delete(),
        'about': p.about?.isNotEmpty == true ? p.about : FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
        if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Error publishing profile: $e');
      return false;
    }
  }

  Future<bool> remove(String uid) async {
    try {
      await _profiles.doc(uid).delete();
      return true;
    } catch (e) {
      debugPrint('Error removing profile: $e');
      return false;
    }
  }
}
