import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/services/user_service.dart';

final authProvider = StreamProvider.autoDispose<AppUser?>((ref) async* {
  
  // create a stream provides continues values (user/null)
  final Stream<User?> authStateStream = FirebaseAuth.instance.authStateChanges();
  
  await for (final User? firebaseUser in authStateStream) {
    if (firebaseUser != null) {
      try {
        // Try to get user data from Firestore
        final userData = await UserService.getAppUser(firebaseUser.uid);
        
        if (userData != null) {
          // If we have user data in Firestore, use that
          yield userData;
        } else {
          // If we don't have user data in Firestore yet, use basic auth info
          yield AppUser(uid: firebaseUser.uid, email: firebaseUser.email!);
        }
      } catch (e) {
        // If there's an error getting Firestore data, fall back to basic auth info
        print('Error fetching user data: $e');
        yield AppUser(uid: firebaseUser.uid, email: firebaseUser.email!);
      }
    } else {
      yield null;
    }
  }
});