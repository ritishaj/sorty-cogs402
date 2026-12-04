import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours and type for the app.
///
/// The palette is DreamStill's (dreamstill.ca, `assets/css/styles.css`
/// `:root`): cream pages, forest-green ink and buttons, lime highlights and
/// pastel mint / sky / pink / gold / lavender tiles. The site's pastels are
/// too light for text, so each hue also has a darker `…Text` shade, checked
/// at 4.5:1 or better on white, the cream page and its own pale tile.
/// See docs/design/dreamstill-brand.md.
class Figma {
  Figma._();

  // ── DreamStill brand colours (exact site values) ──────────────────────────
  /// Primary: buttons, links, selected states. White text on it is 9.9:1.
  static const Color forest = Color(0xFF064D3B);
  /// Headings and body text (site `--ink`).
  static const Color ink = Color(0xFF17342A);
  /// Brand highlight: badges, "new" chips, focus fills. Use [ink] or [forest]
  /// text on it, never white.
  static const Color lime = Color(0xFFD7EF70);
  /// Mid green for borders, progress and outlines. Not for text (3.3:1).
  static const Color leaf = Color(0xFF739A33);
  /// Warm call-to-action accent (site `--coral`). Large shapes and icons only;
  /// use [coralText] for small text.
  static const Color coral = Color(0xFFFF664F);
  /// Stars, points and other gold accents, with dark text.
  static const Color gold = Color(0xFFF3CF4F);
  static const Color pink = Color(0xFFF7B6CF);

  // ── Pages and surfaces ───────────────────────────────────────────────────
  /// The page behind white cards (site `--cream`).
  static const Color page = Color(0xFFFFF9ED);
  /// A slightly deeper warm panel (site `--paper`), for tiles on the page.
  static const Color paper = Color(0xFFF7F1E3);
  /// Fill for text fields and quiet chips.
  static const Color field = Color(0xFFF3EFE3);
  /// Loading placeholders.
  static const Color skeleton = Color(0xFFECE9DD);

  /// Pale tiles: the site's pastels mixed 45% with white.
  static const Color limeSoft = Color(0xFFEDF8BF);
  static const Color mint = Color(0xFFE2F4EC);
  static const Color sky = Color(0xFFD8EDF5);
  static const Color pinkSoft = Color(0xFFFBDEE9);
  static const Color goldSoft = Color(0xFFFAE9B0);
  static const Color lavenderSoft = Color(0xFFEEE6FF);

  // ── Text and icon shades ────────────────────────────────────────────────
  /// Secondary text (6.4:1 on cream).
  static const Color inkSoft = Color(0xFF4A6159);
  /// Hints and captions (5:1 on cream).
  static const Color muted = Color(0xFF56685F);
  static const Color leafText = Color(0xFF557226);
  static const Color skyText = Color(0xFF236C85);
  static const Color goldText = Color(0xFF7A6108);
  static const Color coralText = Color(0xFFB23A26);
  static const Color pinkText = Color(0xFFBF1556);
  static const Color lavenderText = Color(0xFF6B4FBF);

  static const Color night = Color(0xFF0B1F18);
  static const Color outline = Color(0xFFDFDDD2);
  static const Color shadow = Color(0x59122D22);

  /// The colour for each outcome, as text- and icon-safe shades.
  static Color decision(String d) => switch (d.toLowerCase()) {
        'resell' => leafText,
        'donate' => skyText,
        'recycle' => goldText,
        'repair' => coralText,
        'keep' => lavenderText,
        _ => forest,
      };

  /// The big green banner. Both ends carry white text at 9.9:1 or better.
  static LinearGradient get heroGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [forest, Color(0xFF0C4435)],
      );

  /// Shared shape and depth, so cards, chips and buttons match.
  /// The site's cards use 22px corners (`--radius-md`) and 14px for small
  /// pieces (`--radius-sm`).
  static const double radius = 22;
  static const double radiusSmall = 14;
  static const double cardElevation = 3;

  // ── Surfaces ────────────────────────────────────────────────────────────
  // Cards are set apart by spacing, a light blurred shadow and a subtle
  // fill, not by outlines. Only controls (text fields, unselected chips)
  // keep a thin edge, because WCAG 1.4.11 asks for a 3:1 boundary on them.

  /// The thin edge on text fields, unselected chips and outlined buttons:
  /// at least 3:1 on white, the page and every pale tile.
  static const Color edge = Color(0xFF7F8D85);
  static const BorderSide fieldSide = BorderSide(color: edge, width: 1);

  /// A chip's outline: none when selected (its lime fill shows that), and
  /// the quiet [fieldSide] edge when not.
  static BorderSide chipSide(bool selected) => selected ? BorderSide.none : fieldSide;

  /// Light elevation under cards that stand on the page.
  static const List<BoxShadow> lift = [
    BoxShadow(color: Color(0x1417342A), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A17342A), blurRadius: 3, offset: Offset(0, 1)),
  ];
  /// Smaller, for pressed cards and floating buttons.
  static const List<BoxShadow> liftSmall = [
    BoxShadow(color: Color(0x1217342A), blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// A card that stands on the page: [color] fill, rounded, light shadow.
  static BoxDecoration surface(Color color, {double radius = Figma.radius, bool shadow = true}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? lift : null,
      );

  /// Pill-shaped buttons, without an outline.
  static const OutlinedBorder pill = StadiumBorder();

  /// A solid secondary button: lime with ink text, like the site's
  /// `.button.lime`. Outline-only buttons are easy to miss.
  static ButtonStyle get secondaryButton => FilledButton.styleFrom(
        backgroundColor: lime,
        foregroundColor: ink,
        elevation: 0,
        minimumSize: const Size(48, 48),
        textStyle: GoogleFonts.alegreyaSans(fontSize: 16, fontWeight: FontWeight.w800),
        shape: pill,
      );

  /// Serif display font used for headings in the Figma.
  static TextStyle heading(double size, {Color color = ink, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.alegreya(fontSize: size, color: color, fontWeight: weight, height: 1.15);

  static TextStyle body(double size, {Color color = inkSoft, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.alegreyaSans(fontSize: size, color: color, fontWeight: weight);

  /// A tinted tile: a flat, subtle fill with no outline or shadow, so it
  /// sits quietly inside a card. Use [surface] for a card on its own.
  static BoxDecoration card(Color color, {double radius = 20}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      );
}
