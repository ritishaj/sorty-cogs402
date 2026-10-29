import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours and type taken from the Figma frames in docs/figma/.
class Figma {
  Figma._();

  static const Color lavender = Color(0xFFA8A3F0);
  static const Color lavenderDark = Color(0xFF8F89E8);
  static const Color pink = Color(0xFFF5DCE8);
  static const Color peach = Color(0xFFF8E1CC);
  static const Color orange = Color(0xFFE8A35C);
  static const Color profileOrange = Color(0xFFF2BC7E);
  static const Color cream = Color(0xFFFFF4DF);
  static const Color ink = Color(0xFF2B1E2F);
  static const Color inkSoft = Color(0xFF5E5363);
  static const Color muted = Color(0xFF9A93A0);
  static const Color night = Color(0xFF0E0B10);

  /// Serif display font used for headings in the Figma.
  static TextStyle heading(double size, {Color color = ink, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.alegreya(fontSize: size, color: color, fontWeight: weight, height: 1.15);

  static TextStyle body(double size, {Color color = inkSoft, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.alegreyaSans(fontSize: size, color: color, fontWeight: weight);

  static BoxDecoration card(Color color, {double radius = 20}) =>
      BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius));
}
