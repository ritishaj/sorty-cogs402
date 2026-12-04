// Runs before every test file: loads the app's bundled fonts up front, so
// no test finishes while a font is still loading in the background.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/figma.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await GoogleFonts.pendingFonts([
    // Every weight the app uses (FontWeight.bold is w700).
    for (final w in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) ...[
      Figma.heading(16, weight: w),
      Figma.body(16, weight: w),
    ],
    // Bold labels, eyebrows and buttons in DreamStill's style (body font only).
    Figma.body(16, weight: FontWeight.w800),
  ]);
  await testMain();
}
