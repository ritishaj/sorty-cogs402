import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/services/user_service.dart';

class AuthService {

  /// Set while an account is being created in this session, so the app
  /// shows onboarding even if the sign-in event arrives before the profile
  /// is written. Cleared when onboarding ends.
  static bool justSignedUp = false;

  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // sign up a new user
  static Future<AppUser?> signUp(String email, String password) async {

    // Set before the account exists: the sign-in event can fire first.
    justSignedUp = true;
    try {
      final UserCredential credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await UserService.markNeedsOnboarding(credential.user!.uid, credential.user!.email!);
        return AppUser(
            uid: credential.user!.uid,
            email: credential.user!.email!,
        );
      }
      justSignedUp = false;
      return null;

    } catch (e) {
      justSignedUp = false;
      throw Exception(e);
    }
  }

  // logging in
  static Future<AppUser?> signIn(String email, String password) async {

    try {
      final UserCredential credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return AppUser(
          uid: credential.user!.uid, 
          email: credential.user!.email!
        );
      }
      return null;

    } on FirebaseAuthException {
      rethrow; // the form explains it with signInErrorMessage
    }
  }

  /// A plain explanation for a Firebase sign-in error code.
  static String signInErrorMessage(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'Incorrect login credentials.';
      case 'network-request-failed':
        return 'Couldn’t connect. Check your internet connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a little, then try again.';
      case 'user-disabled':
        return 'This account has been turned off.';
      default:
        return 'Couldn’t sign in right now. Please try again.';
    }
  }

  // logging out
  static Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

}