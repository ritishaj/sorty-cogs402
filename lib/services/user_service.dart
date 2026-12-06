import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sorty/models/reminder_prefs.dart';
import 'package:sorty/models/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _usersCollection = _firestore.collection('users');

  // A simple cache to avoid excessive Firestore reads
  static final Map<String, AppUser> _userCache = {};

  // Create or update a user profile in Firestore
  static Future<bool> saveUserProfile({
    required String uid, 
    required String email, 
    required String? name, 
    required String? profileImageUrl,
    String? profileType,
    String? location,
  }) async {
    try {
      // User data to be stored
      final userData = {
        'email': email,
        'name': name,
        'profileImageUrl': profileImageUrl,
        if (profileType != null) 'profileType': profileType,
        if (location != null) 'location': location,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add or update user document
      await _usersCollection.doc(uid).set(userData, SetOptions(merge: true));
      
      // Force a refresh of the current user to ensure immediate update
      await FirebaseAuth.instance.currentUser?.reload();
      
      return true;
    } catch (e) {
      print('Error saving user profile: $e');
      return false;
    }
  }

  // Save the item types a user or organization wants (demo wishlist)
  static Future<bool> saveWishlist(String uid, List<String> itemTypes) async {
    try {
      await _usersCollection.doc(uid).set({'wishlist': itemTypes}, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error saving wishlist: $e');
      return false;
    }
  }

  /// A brand-new account: show the 3-step onboarding, even if the app is
  /// closed before it's finished.
  static Future<bool> markNeedsOnboarding(String uid, String email) async {
    try {
      await _usersCollection.doc(uid).set({'email': email, 'needsOnboarding': true}, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error marking onboarding: $e');
      return false;
    }
  }

  /// Onboarding finished (or skipped). [frequency] is the step 3 answer, or
  /// null when skipped, which keeps the default.
  static Future<bool> finishOnboarding(String uid, {String? frequency}) async {
    try {
      await _usersCollection.doc(uid).set({
        'needsOnboarding': false,
        'onboardedAt': FieldValue.serverTimestamp(),
        if (frequency != null) 'nudgeFrequency': frequency,
      }, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error finishing onboarding: $e');
      return false;
    }
  }

  /// The "How Sorty works" tutorial was finished or skipped.
  static Future<bool> markTutorialSeen(String uid) async {
    try {
      await _usersCollection.doc(uid).set({'tutorialSeenAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error saving tutorial: $e');
      return false;
    }
  }

  /// How often the clear-out prompt shows on Home (Settings).
  /// Settings > Reminders: how often, how (app, text, email) and what about.
  static Future<bool> saveReminders(String uid, String frequency, ReminderPrefs prefs) async {
    try {
      await _usersCollection.doc(uid).set({'nudgeFrequency': frequency, 'reminders': prefs.toMap()}, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error saving reminders: $e');
      return false;
    }
  }

  static Future<bool> saveNudgeFrequency(String uid, String frequency) async {
    try {
      await _usersCollection.doc(uid).set({'nudgeFrequency': frequency}, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error saving nudge frequency: $e');
      return false;
    }
  }

  // Save the clear-out goal (or that the nudge was dismissed). `season` is
  // the nudge shown (e.g. 'moving'); `period` is 'week' or 'season'.
  static Future<bool> saveClearOutGoal(String uid, {required int target, required String status, required String season, String period = ClearOutGoal.week}) async {
    try {
      final now = Timestamp.now();
      await _usersCollection.doc(uid).set({
        'clearOutGoal': {'target': target, 'status': status, 'season': season, 'period': period, 'startedAt': now},
        'clearOutGoalHistory': FieldValue.arrayUnion([
          {'target': target, 'status': status, 'season': season, 'period': period, 'at': now},
        ]),
      }, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error saving clear-out goal: $e');
      return false;
    }
  }

  // Change the target of the current goal, or stop it. Its start and length
  // stay the same; the history keeps every change so the study can see them.
  static Future<bool> updateClearOutGoal(String uid, ClearOutGoal goal, {int? target, bool cancel = false}) async {
    try {
      final status = cancel ? 'cancelled' : 'changed';
      await _usersCollection.doc(uid).set({
        'clearOutGoal': {
          'target': target ?? goal.target,
          'status': cancel ? 'cancelled' : 'accepted',
          'period': goal.period,
          'startedAt': Timestamp.fromDate(goal.startedAt),
        },
        'clearOutGoalHistory': FieldValue.arrayUnion([
          {'status': status, 'from': goal.target, 'target': target ?? goal.target, 'goalStartedAt': Timestamp.fromDate(goal.startedAt), 'at': Timestamp.now()},
        ]),
      }, SetOptions(merge: true));
      _userCache.remove(uid);
      return true;
    } catch (e) {
      print('Error updating clear-out goal: $e');
      return false;
    }
  }

  // Record interest in a DreamStill event
  static Future<bool> saveEventInterest(String uid, String eventId) async {
    try {
      await _usersCollection.doc(uid).set({'interestedEvents': FieldValue.arrayUnion([eventId])}, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error saving event interest: $e');
      return false;
    }
  }

  // Get user data from Firestore
  static Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final docSnapshot = await _usersCollection.doc(uid).get();
      
      if (docSnapshot.exists) {
        return docSnapshot.data() as Map<String, dynamic>;
      }
      
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }
  
  // Get user as AppUser object
  static Future<AppUser?> getAppUser(String uid) async {
    try {
      // Check if we have a cached user
      if (_userCache.containsKey(uid)) {
        return _userCache[uid];
      }
      
      final userData = await getUserData(uid);
      
      if (userData != null) {
        final appUser = AppUser.fromFirestore(uid, userData);
        // Cache the user data
        _userCache[uid] = appUser;
        return appUser;
      }
      
      return null;
    } catch (e) {
      print('Error getting AppUser: $e');
      return null;
    }
  }
  
  // Clear user cache to force a fresh fetch from Firestore
  static Future<void> clearUserCache(String uid) async {
    _userCache.remove(uid);
  }
  
  // Manually set the user cache (for avoiding Firestore delays)
  static Future<void> setUserCache(String uid, AppUser user) async {
    _userCache[uid] = user;
  }
} 