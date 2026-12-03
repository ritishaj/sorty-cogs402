import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

/// Building blocks for the card style borrowed from the `develop` branch:
/// white cards with a soft shadow, small tinted icon badges and gentle
/// entrance motion. Colours and fonts stay the app's own (see [Figma]).

/// The soft shadow under white cards.
const List<BoxShadow> softShadow = [
  BoxShadow(color: Color(0x142B1E2F), blurRadius: 14, offset: Offset(0, 4)),
];

/// A faint outline as well as the shadow, so white cards stand out on the
/// app's white pages (`develop` used an off-white page instead).
BoxDecoration softCardDecoration({Color color = Colors.white, double radius = 18}) =>
    BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius), border: Border.all(color: Figma.outline), boxShadow: softShadow);

/// A white card with a soft shadow. Give it a [title] for a heading row with
/// an icon badge, and a [hint] for a short line under the heading.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.title, this.icon, this.hint, this.padding = const EdgeInsets.all(16), this.color = Colors.white});
  final Widget child;
  final String? title;
  final IconData? icon;
  final String? hint;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: softCardDecoration(color: color),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null) ...[
          Row(children: [
            if (icon != null) ...[
              IconBadge(icon!, size: 32),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Semantics(header: true, child: Text(title!, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700))),
            ),
          ]),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint!, style: Figma.body(13)),
          ],
          const SizedBox(height: 12),
        ],
        child,
      ]),
    );
  }
}

/// A rounded square with a tinted background behind an icon.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color = Figma.lavenderDark, this.size = 40});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(size * 0.3)),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

/// A tappable card that leads somewhere: badge, title, subtitle and an arrow.
/// Text that always takes [lines] lines, so boxes side by side or in a list
/// keep the same height whether their text wraps or not. Longer text ends in "…".
class LinesText extends StatelessWidget {
  const LinesText(this.text, {super.key, required this.style, this.lines = 2, this.textAlign = TextAlign.start});
  final String text;
  final TextStyle style;
  final int lines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: textAlign == TextAlign.center ? Alignment.topCenter : AlignmentDirectional.topStart,
      children: [
        // An invisible block of empty lines sets the height.
        ExcludeSemantics(child: Text('\n' * (lines - 1), style: style, maxLines: lines)),
        Text(text, style: style, maxLines: lines, overflow: TextOverflow.ellipsis, textAlign: textAlign),
      ],
    );
  }
}

class LinkCard extends StatelessWidget {
  const LinkCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap, this.color = Figma.lavenderDark});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: softCardDecoration(),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              IconBadge(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(subtitle, style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Figma.ink),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A small rounded label. [warning] marks damage.
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.warning = false});
  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warning ? Figma.peach : const Color(0xFFF3F0F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(label, style: Figma.body(13, color: warning ? Figma.orangeText : Figma.ink, weight: FontWeight.w600)),
    );
  }
}

/// Fades and slides its child up into place after [delay]. Shown straight
/// away when the phone asks for reduced motion.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = Duration.zero, this.duration = const Duration(milliseconds: 420)});
  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  // The delay is the start of one animation, so no separate timer is left running.
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.delay + widget.duration);
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(widget.delay.inMicroseconds / (widget.delay + widget.duration).inMicroseconds, 1, curve: Curves.easeOutCubic),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(offset: Offset(0, 16 * (1 - _t.value)), child: child),
      ),
    );
  }
}

/// Underlined section tabs, like the `develop` Community tab bar.
class SectionTabs extends StatelessWidget {
  const SectionTabs({super.key, required this.labels, required this.selected, required this.onSelected});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Figma.outline))),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: labels[i],
              excludeSemantics: true,
              // Same action, so screen readers can use it (excludeSemantics drops the child's).
              onTap: () => onSelected(i),
              child: InkWell(
                onTap: () => onSelected(i),
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: i == selected ? Figma.lavenderDark : Colors.transparent, width: 3)),
                  ),
                  child: Text(
                    labels[i],
                    style: Figma.body(16, color: i == selected ? Figma.lavenderDark : Figma.inkSoft, weight: i == selected ? FontWeight.w700 : FontWeight.w500),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Page furniture from `main`: off-white pages with a big bold title and a
// grey line under it, uppercase group labels, grey filled inputs and solid
// 52px buttons.
// ---------------------------------------------------------------------------

/// The app bar for pages opened on top of a tab: just the back arrow, on the
/// page colour. The page's title is a [PageHeader] in the body.
PreferredSizeWidget pageAppBar({List<Widget>? actions, Color color = Figma.page}) => AppBar(
      backgroundColor: color,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: Figma.ink),
      actions: actions,
    );

/// A page's title and the line under it, with an optional badge on the right.
class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {super.key, this.subtitle, this.icon, this.trailing});
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(title, style: Figma.heading(30, weight: FontWeight.w700))),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: Figma.body(15, color: Figma.muted)),
            ],
          ]),
        ),
        if (icon != null) ...[const SizedBox(width: 12), IconBadge(icon!, size: 46)],
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// A small uppercase label above a group of cards.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 0, 10),
        child: Semantics(
          header: true,
          child: Text(text.toUpperCase(), style: Figma.body(13, color: Figma.muted, weight: FontWeight.w700).copyWith(letterSpacing: 1.2)),
        ),
      );
}

/// A grey filled text field with an optional icon, as on `main`.
InputDecoration softInput(String hint, {IconData? icon, Widget? suffix}) => InputDecoration(
      hintText: hint,
      hintStyle: Figma.body(15, color: Figma.muted),
      prefixIcon: icon == null ? null : Icon(icon, color: Figma.inkSoft, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF1EEF4),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Figma.lavenderDark, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.5)),
    );

/// The main solid purple button.
ButtonStyle primaryButton({Color color = Figma.lavenderDark}) => FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 52),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

/// A grey block shown where content will appear once it has loaded, so the
/// page keeps its shape instead of jumping when the data arrives.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.height = 16, this.width = double.infinity, this.radius = 8, this.color = const Color(0xFFECE9F1)});
  final double height;
  final double width;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
      );
}

/// Groups placeholders so screen readers hear "Loading" once, not each block.
class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key, required this.child, this.label = 'Loading'});
  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(container: true, label: label, excludeSemantics: true, child: child);
}
