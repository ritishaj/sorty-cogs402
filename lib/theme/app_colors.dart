import 'package:flutter/material.dart';
import 'figma.dart';

/// Older colour names, kept so screens that use them follow the DreamStill
/// palette in [Figma]. Prefer [Figma] in new code.
class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Figma.forest;
  static const Color primaryLight = Figma.leaf;
  static const Color primaryDark = Figma.ink;

  // Accent palette
  static const Color accent = Figma.coral;
  static const Color accentLight = Figma.pink;

  // Semantic colors
  static const Color success = Figma.leafText;
  static const Color warning = Figma.goldText;
  static const Color error = Color(0xFFB3261E);
  static const Color info = Figma.skyText;

  // Decision colors: the same text-safe shades as [Figma.decision].
  static const Color resell = Figma.leafText;
  static const Color donate = Figma.skyText;
  static const Color recycle = Figma.goldText;
  static const Color repair = Figma.coralText;

  // Neutrals
  static const Color background = Figma.page;
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Figma.field;
  static const Color textPrimary = Figma.ink;
  static const Color textSecondary = Figma.inkSoft;
  static const Color textTertiary = Figma.muted;
  static const Color divider = Figma.outline;
  static const Color border = Color(0xFFCFCBBE);

  // Card backgrounds
  static const Color cardPink = Figma.pinkSoft;
  static const Color cardBlue = Figma.sky;
  static const Color cardGreen = Figma.mint;
  static const Color cardOrange = Figma.goldSoft;
  static const Color cardPurple = Figma.lavenderSoft;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Figma.forest, Color(0xFF0C4435)],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Figma.pink, Figma.goldSoft],
  );

  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Figma.leaf, Figma.lime],
  );
}
