import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/providers/auth_provider.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/welcome/start.dart';
import 'package:sorty/theme/app_theme.dart';
import 'package:sorty/theme/app_colors.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';

import 'web_registrations_stub.dart'
    if (dart.library.html) 'web_registrations.dart';

const bool useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');

Future<void> _connectToEmulators() async {
  const host = String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
  await FirebaseStorage.instance.useStorageEmulator(host, 9199);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The fonts ship with the app (assets/google_fonts/), so nothing is
  // downloaded at launch and text is never drawn twice in different fonts.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Alegreya', 'AlegreyaSans']) {
      final license = await rootBundle.loadString('assets/google_fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks([font], license);
    }
  });
  
  if (kIsWeb) {
    registerWebViews();
  }
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (useEmulators) {
    await _connectToEmulators();
    if (kDebugMode) {
      print('Connected to Firebase Emulators');
    }
  }

  // Load the fonts before the first frame, so the first screen is drawn once.
  await GoogleFonts.pendingFonts([
    for (final w in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) ...[
      Figma.heading(16, weight: w),
      Figma.body(16, weight: w),
    ],
  ]);

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sorty',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer(
        builder: (context, ref, child) {
          final AsyncValue<AppUser?> user = ref.watch(authProvider);
          
          return user.when(
            data: (user) {
              if (user == null) {
                return const StartScreen();
              }
              return MainNavigation(
                key: MainNavigation.navigationKey,
                user: user,
              );
            }, 
            error: (error, __) => Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: Text(
                  'Unable to load. Please try again.',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ),
            loading: () => const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          );
        }
      ),
    );
  }
}