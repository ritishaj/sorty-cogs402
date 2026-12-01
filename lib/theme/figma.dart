import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours and type taken from the Figma frames in docs/figma/.
class Figma {
  Figma._();

  static const Color lavender = Color(0xFFA8A3F0);
  /// Deep enough for white text on it (5.6:1) and for purple text on the
  /// off-white page (5.3:1) and on lilac tints (4.9:1).
  static const Color lavenderDark = Color(0xFF5D55D6);
  static const Color pink = Color(0xFFF5DCE8);
  static const Color peach = Color(0xFFF8E1CC);
  static const Color orange = Color(0xFFE8A35C);
  static const Color profileOrange = Color(0xFFF2BC7E);
  static const Color cream = Color(0xFFFFF4DF);
  static const Color ink = Color(0xFF2B1E2F);
  static const Color inkSoft = Color(0xFF5E5363);
  /// Grey for hints; readable on white and cream (5.5:1 and 5:1).
  static const Color muted = Color(0xFF6E6675);
  static const Color night = Color(0xFF0E0B10);
  /// Orange and green for small text and icons. The lighter [orange] stays for
  /// backgrounds and stars, where it's paired with dark text.
  static const Color orangeText = Color(0xFF915415);
  static const Color greenText = Color(0xFF416C4B);
  static const Color outline = Color(0xFFE2DDE6);
  static const Color shadow = Color(0x592B1E2F);

  /// Off-white page behind white cards, as on `main` (tinted to the palette).
  static const Color page = Color(0xFFF8F7FC);
  /// Pale tiles for shortcuts and stats, after `main`'s pastel cards.
  static const Color mint = Color(0xFFEDF6EF);
  static const Color sky = Color(0xFFEAF1FA);
  static const Color lilac = Color(0xFFF1EEFC);

  /// The big purple banner (`main`'s hero). Both ends are dark enough for
  /// white text, unlike `main`'s lighter purples.
  static LinearGradient get heroGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [lavenderDark, Color.lerp(lavenderDark, ink, 0.3)!],
      );

  /// Shared shape and depth, so cards, chips and buttons match.
  static const double radius = 20;
  static const double radiusSmall = 14;
  static const double cardElevation = 3;

  /// A solid secondary button: pink with dark text. Outline-only buttons are easy to miss.
  static ButtonStyle get secondaryButton => FilledButton.styleFrom(
        backgroundColor: pink,
        foregroundColor: ink,
        elevation: 1,
        shadowColor: shadow,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSmall)),
      );

  /// Serif display font used for headings in the Figma.
  static TextStyle heading(double size, {Color color = ink, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.alegreya(fontSize: size, color: color, fontWeight: weight, height: 1.15);

  static TextStyle body(double size, {Color color = inkSoft, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.alegreyaSans(fontSize: size, color: color, fontWeight: weight);

  static BoxDecoration card(Color color, {double radius = 20}) =>
      BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius));
}
