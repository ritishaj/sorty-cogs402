import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

/// A card you can tap: soft shadow plus an arrow, so it reads as a button.
/// Cards that only show information stay flat, so the two are easy to tell apart.
class TapCard extends StatelessWidget {
  const TapCard({super.key, required this.color, required this.onTap, required this.child, this.padding = const EdgeInsets.all(18), this.showArrow = true});
  final Color color;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      elevation: Figma.cardElevation,
      shadowColor: Figma.shadow,
      borderRadius: BorderRadius.circular(Figma.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(Figma.radius),
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Row(children: [
            Expanded(child: child),
            if (showArrow) ...[
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Figma.ink, size: 26),
            ],
          ]),
        ),
      ),
    );
  }
}

/// A section heading that groups the cards below it.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Semantics(header: true, child: Text(text, style: Figma.heading(21))),
      );
}
