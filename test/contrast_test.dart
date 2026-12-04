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
    ('hints on cream', Figma.muted, Figma.paper, 4.5),
    ('chip labels on pink (selected chips)', Figma.ink, Figma.pink, 4.5),
    ('body on pale pink cards', Figma.inkSoft, Figma.pinkSoft, 4.5),
    ('body on gold cards', Figma.inkSoft, Figma.goldSoft, 4.5),
    ('dark text on lime', Figma.ink, Figma.lime, 4.5),
    ('dark text on gold (Reject, reminders)', Figma.ink, Figma.gold, 4.5),
    ('white text on forest buttons', white, Figma.forest, 4.5),
    ('white text on dark buttons', white, Figma.ink, 4.5),
    ('gold text on white (Cancel, Stop)', Figma.goldText, white, 4.5),
    ('gold text on cream', Figma.goldText, Figma.paper, 4.5),
    ('green text on white (Claimed, Done)', Figma.leafText, white, 4.5),
    ('green text on cream', Figma.leafText, Figma.paper, 4.5),
    ('Sorty title (34px bold)', Figma.forest, white, 3),
    ('first screen text on lime', Figma.ink, Figma.lime, 4.5),
    for (final d in ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep']) ('$d option name on white', decisionColor(d), white, 4.5),
    // The result card fades from the decision colour to a darker shade, so its lightest point is the decision colour.
    for (final d in ['Resell', 'Donate', 'Recycle', 'Repair']) ('white text on the $d result card', white, decisionColor(d), 4.5),
    ('gold text on damage chips', Figma.goldText, Figma.goldSoft, 4.5),
    ('dark text on grey chips', Figma.ink, Figma.field, 4.5),
    ('body text on the cream page', Figma.inkSoft, Figma.page, 4.5),
    ('hints on the cream page', Figma.muted, Figma.page, 4.5),
    for (final (n, c) in [('mint', Figma.mint), ('sky', Figma.sky), ('lime', Figma.limeSoft), ('cream', Figma.paper)]) ('body text on $n tiles', Figma.inkSoft, c, 4.5),
    ('green text on mint (impact card)', Figma.leafText, Figma.mint, 4.5),
    ('white text on the green banner (dark end)', white, Figma.heroGradient.colors.last, 4.5),
    ('forest text on the white banner button', Figma.forest, white, 4.5),
    ('tip banner small text', Figma.mint, Figma.forest, 4.5),
    ('forest text on lime (Required, Share pill)', Figma.forest, Figma.limeSoft, 4.5),
    ('hints in grey inputs', Figma.muted, Figma.field, 4.5),
    ('error text on its pink box', const Color(0xFFB3261E), const Color(0xFFFCE8E6), 4.5),
    ('liked heart count colour on white', Figma.pinkText, white, 3),
    ('white text on forest selected chips', white, Figma.forest, 4.5),
    ('group labels on the page', Figma.muted, Figma.page, 4.5),
    ('forest text on lime highlights', Figma.forest, Figma.lime, 4.5),
    ('coral text on white', Figma.coralText, white, 4.5),
    ('coral text on the cream page', Figma.coralText, Figma.page, 4.5),
    for (final (n, c) in [('pink', Figma.pinkSoft), ('gold', Figma.goldSoft), ('lavender', Figma.lavenderSoft)]) ('dark text on $n tiles', Figma.ink, c, 4.5),
    for (final (n, c) in [('lime', Figma.limeSoft), ('mint', Figma.mint), ('cream', Figma.paper), ('sky', Figma.sky)]) ('dark text on $n community cards', Figma.ink, c, 4.5),
    // Cards have no outline, but controls keep a thin edge (WCAG 1.4.11, 3:1).
    for (final (n, c) in [('white', white), ('the page', Figma.page), ('paper', Figma.paper), ('lime', Figma.limeSoft), ('mint', Figma.mint)])
      ('field and chip edges on $n', Figma.edge, c, 3.0),
  ];

  for (final (name, fg, bg, needed) in pairs) {
    test(name, () => expect(ratio(fg, bg), greaterThanOrEqualTo(needed), reason: '${ratio(fg, bg).toStringAsFixed(2)}:1'));
  }

  test('the check itself is right (black on white is 21:1)', () => expect(ratio(Colors.black, white), closeTo(21, 0.01)));
}
