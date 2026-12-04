import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

/// Building blocks in DreamStill's colours (dreamstill.ca): borderless cards
/// set apart by spacing, a light shadow and subtle fills; pill buttons and
/// tags, coral-dot eyebrows, small tinted icon badges and gentle motion.
/// Colours and fonts come from [Figma].

/// The light shadow under cards (see [Figma.lift]).
const List<BoxShadow> softShadow = Figma.lift;

/// A white card with no outline and a light shadow, so it lifts off the
/// cream page.
BoxDecoration softCardDecoration({Color color = Colors.white, double radius = 18}) =>
    Figma.surface(color, radius: radius);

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
  const IconBadge(this.icon, {super.key, this.color = Figma.forest, this.size = 40});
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
  const LinkCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap, this.color = Figma.forest});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onTap: onTap,
      radius: 18,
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
          const Icon(Icons.arrow_forward_rounded, color: Figma.ink, size: 20),
        ]),
      ),
    );
  }
}

/// A card you can tap. While pressed it sinks slightly and its shadow
/// shrinks, the touch version of the site's hover lift on `.card`.
/// It stays still when the phone asks for reduced motion.
class PressableCard extends StatefulWidget {
  const PressableCard({super.key, required this.child, required this.onTap, this.color = Colors.white, this.radius = 18});
  final Widget child;
  final VoidCallback onTap;
  final Color color;
  final double radius;

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pressed = _down && !still;
    final r = BorderRadius.circular(widget.radius);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, pressed ? 1 : 0, 0),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: r,
        boxShadow: pressed ? Figma.liftSmall : Figma.lift,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: r,
          onTap: widget.onTap,
          onHighlightChanged: _set,
          child: widget.child,
        ),
      ),
    );
  }
}

/// A lime pill with a coral dot, like the site's
/// `.status-badge` ("NOW LIVE"). For short news-style labels.
class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, this.color = Figma.lime});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const _Dot(),
          const SizedBox(width: 6),
          Flexible(
            child: Text(text.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Figma.body(12, color: Figma.ink, weight: FontWeight.w800).copyWith(letterSpacing: 0.9)),
          ),
        ]),
      );
}

/// The small coral dot the site puts before eyebrows and badges.
class _Dot extends StatelessWidget {
  const _Dot();
  static const double size = 9;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(width: size, height: size, decoration: const BoxDecoration(color: Figma.coral, shape: BoxShape.circle)),
      );
}

/// A big decorative circle that peeks over the corner of a dark banner, like
/// the pink circle on the site's mission card. Put it first in a [Stack]
/// inside a container that clips.
class CornerBlob extends StatelessWidget {
  const CornerBlob({super.key, this.color = Figma.pink, this.size = 150});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Positioned(
        right: -size * 0.38,
        top: -size * 0.32,
        child: ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      );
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
      // A pill with a subtle fill.
      decoration: BoxDecoration(
        color: warning ? Figma.goldSoft : Figma.field,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Figma.body(13, color: warning ? Figma.goldText : Figma.ink, weight: FontWeight.w600)),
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
                    border: Border(bottom: BorderSide(color: i == selected ? Figma.forest : Colors.transparent, width: 3)),
                  ),
                  child: Text(
                    labels[i],
                    style: Figma.body(16, color: i == selected ? Figma.forest : Figma.inkSoft, weight: i == selected ? FontWeight.w700 : FontWeight.w500),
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

/// A small uppercase label above a group of cards: the site's `.eyebrow`,
/// with its coral dot and wide letter spacing.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 0, 10),
        child: Semantics(
          header: true,
          child: Row(children: [
            const _Dot(),
            const SizedBox(width: 8),
            Flexible(
              child: Text(text.toUpperCase(), style: Figma.body(13, color: Figma.ink, weight: FontWeight.w800).copyWith(letterSpacing: 1.6)),
            ),
          ]),
        ),
      );
}

/// A text field: white, with a thin quiet edge and 16px corners. The edge
/// gives the field the 3:1 boundary contrast WCAG 1.4.11 asks for.
InputDecoration softInput(String hint, {IconData? icon, Widget? suffix}) => InputDecoration(
      hintText: hint,
      hintStyle: Figma.body(15, color: Figma.muted),
      prefixIcon: icon == null ? null : Icon(icon, color: Figma.inkSoft, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: Figma.fieldSide),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: Figma.fieldSide),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Figma.forest, width: 2.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.5)),
    );

/// The main button: solid forest, pill-shaped, with bold text, like the
/// site's `.button`.
ButtonStyle primaryButton({Color color = Figma.forest}) => FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 52),
      elevation: 0,
      textStyle: Figma.body(16, weight: FontWeight.w800),
      shape: Figma.pill,
    );

/// A grey block shown where content will appear once it has loaded, so the
/// page keeps its shape instead of jumping when the data arrives.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.height = 16, this.width = double.infinity, this.radius = 8, this.color = Figma.skeleton});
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
