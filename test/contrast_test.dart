// WCAG text contrast for the colour pairs the study screens use:
// 4.5:1 for normal text, 3:1 for large text (24px+, or 19px+ bold).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/screens/my_sorts.dart' show decisionColor;
import 'package:sorty/theme/figma.dart';

double ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

void main() {
  const white = Colors.white;
  // (description, text, background, needed)
  final pairs = <(String, Color, Color, double)>[
    ('body text on white', Figma.inkSoft, white, 4.5),
    ('hints on white', Figma.muted, white, 4.5),
    ('hints on cream', Figma.muted, Figma.cream, 4.5),
    ('body on pink cards', Figma.inkSoft, Figma.pink, 4.5),
    ('body on peach cards', Figma.inkSoft, Figma.peach, 4.5),
    ('dark text on lavender', Figma.ink, Figma.lavender, 4.5),
    ('dark text on orange (Reject, reminders)', Figma.ink, Figma.orange, 4.5),
    ('white text on purple buttons', white, Figma.lavenderDark, 4.5),
    ('white text on dark buttons', white, Figma.ink, 4.5),
    ('orange text on white (Cancel, Stop)', Figma.orangeText, white, 4.5),
    ('orange text on cream', Figma.orangeText, Figma.cream, 4.5),
    ('green text on white (Claimed, Done)', Figma.greenText, white, 4.5),
    ('green text on cream', Figma.greenText, Figma.cream, 4.5),
    ('Sorty title (34px bold)', Figma.lavenderDark, white, 3),
    ('first screen text on lavender', Figma.ink, Figma.lavender, 4.5),
    for (final d in ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep']) ('$d option name on white', decisionColor(d), white, 4.5),
    // The result card fades from the decision colour to a darker shade, so its lightest point is the decision colour.
    for (final d in ['Resell', 'Donate', 'Recycle', 'Repair']) ('white text on the $d result card', white, decisionColor(d), 4.5),
    ('orange text on damage chips', Figma.orangeText, Figma.peach, 4.5),
    ('dark text on grey chips', Figma.ink, const Color(0xFFF3F0F5), 4.5),
    ('body text on the off-white page', Figma.inkSoft, Figma.page, 4.5),
    ('hints on the off-white page', Figma.muted, Figma.page, 4.5),
    for (final (n, c) in [('mint', Figma.mint), ('sky', Figma.sky), ('lilac', Figma.lilac), ('cream', Figma.cream)]) ('body text on $n tiles', Figma.inkSoft, c, 4.5),
    ('green text on mint (impact card)', Figma.greenText, Figma.mint, 4.5),
    ('white text on the purple banner (dark end)', white, Figma.heroGradient.colors.last, 4.5),
    ('purple text on the white banner button', Figma.lavenderDark, white, 4.5),
    ('tip banner small text', const Color(0xFFD9D3E3), const Color(0xFF2E2742), 4.5),
    ('purple text on lilac (Required, Share pill)', Figma.lavenderDark, Figma.lilac, 4.5),
    ('hints in grey inputs', Figma.muted, const Color(0xFFF1EEF4), 4.5),
    ('error text on its pink box', const Color(0xFFB3261E), const Color(0xFFFCE8E6), 4.5),
    ('liked heart count colour on white', const Color(0xFFC2416B), white, 3),
    ('white text on purple selected chips', white, Figma.lavenderDark, 4.5),
    ('group labels on the page', Figma.muted, Figma.page, 4.5),
    for (final (n, c) in [('lilac', Figma.lilac), ('mint', Figma.mint), ('cream', Figma.cream), ('sky', Figma.sky)]) ('dark text on $n community cards', Figma.ink, c, 4.5),
  ];

  for (final (name, fg, bg, needed) in pairs) {
    test(name, () => expect(ratio(fg, bg), greaterThanOrEqualTo(needed), reason: '${ratio(fg, bg).toStringAsFixed(2)}:1'));
  }

  test('the check itself is right (black on white is 21:1)', () => expect(ratio(Colors.black, white), closeTo(21, 0.01)));
}
