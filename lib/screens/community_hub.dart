import 'package:flutter/material.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/community_feed.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Community → Hub: `main`'s Community page (upcoming events, community
/// tips, local initiatives and "Join the Movement"), filled with the app's
/// real posts and counts instead of made-up ones.
class CommunityHub extends StatelessWidget {
  const CommunityHub({
    super.key,
    required this.tips,
    required this.events,
    required this.listings,
    required this.uid,
    required this.posts,
    required this.onShareTip,
    required this.onSubmitEvent,
    required this.onOpenSection,
  });
  final Stream<List<Tip>> tips;
  final Stream<List<CommunityEvent>> events;
  final Stream<List<SortRecord>> listings;
  final String uid;
  final CommunityPosts posts;
  final VoidCallback onShareTip;
  final VoidCallback onSubmitEvent;
  /// 1 = Items, 2 = Tips, 3 = Events.
  final ValueChanged<int> onOpenSection;

  /// Kinds of drop-off spot on the map, introduced as `main`'s "Local
  /// initiatives". Each opens the map filtered to that kind.
  static const initiatives = [
    ('Recycle', 'Textile recycling', 'Too worn to wear? Recycle the fabric instead.', Icons.recycling),
    ('Repair', 'Repair & mending', 'Fix zips, buttons and hems instead of replacing.', Icons.handyman_outlined),
    ('Donate', 'Donation drop-offs', 'Charities and thrift stores for wearable clothes.', Icons.volunteer_activism_outlined),
    ('Resell', 'Resale & consignment', 'Shops that buy or sell good pieces for you.', Icons.storefront_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CommunityEvent>>(
      stream: events,
      builder: (context, eventSnap) {
        final now = DateTime.now();
        final posted = (eventSnap.data ?? const <CommunityEvent>[]).where((e) => e.startsAt.isAfter(now.subtract(const Duration(hours: 6)))).toList();
        final upcoming = [sampleSwapEvent(now), ...posted]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        return StreamBuilder<List<Tip>>(
          stream: tips,
          builder: (context, tipSnap) {
            final allTips = tipSnap.data ?? const <Tip>[];
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _title('Upcoming events', onSeeAll: () => onOpenSection(3)),
              SizedBox(
                height: 186,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: upcoming.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => _eventCard(upcoming[i], communityTints[i % communityTints.length], now),
                ),
              ),
              const SizedBox(height: 28),
              _title('Community tips', action: _sharePill()),
              if (tipSnap.hasError)
                Text('Couldn’t load tips. Check your connection.', style: Figma.body(14), textAlign: TextAlign.center)
              else if (!tipSnap.hasData)
                const LoadingBlock(
                  label: 'Loading tips',
                  child: Column(children: [Skeleton(height: 96, radius: 16), SizedBox(height: 12), Skeleton(height: 96, radius: 16), SizedBox(height: 12)]),
                )
              else if (allTips.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: softCardDecoration(radius: 16),
                  child: Text('No tips yet. Be the first to share one!', style: Figma.body(15), textAlign: TextAlign.center),
                )
              else ...[
                for (final t in allTips.take(3)) ...[
                  TipCard(tip: t, uid: uid, posts: posts),
                  const SizedBox(height: 12),
                ],
                if (allTips.length > 3)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => onOpenSection(2),
                      child: Text('See all ${allTips.length} tips', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700)),
                    ),
                  ),
              ],
              const SizedBox(height: 28),
              _title('Local initiatives'),
              for (final (i, item) in initiatives.indexed) ...[
                _initiativeCard(context, item, communityTints[i % communityTints.length]),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),
              StreamBuilder<List<SortRecord>>(
                stream: listings,
                builder: (context, s) {
                  final free = (s.data ?? const <SortRecord>[]).where((r) => r.onBoard).length + demoListings.length;
                  final approvedTips = allTips.where((t) => !t.pending).length;
                  return _joinBanner(upcoming.length, approvedTips, free);
                },
              ),
            ]);
          },
        );
      },
    );
  }

  Widget _title(String text, {VoidCallback? onSeeAll, Widget? action}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: Figma.heading(22, weight: FontWeight.w700)))),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: Text('See all', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700))),
          if (action != null) action,
        ]),
      );

  Widget _sharePill() => Semantics(
        button: true,
        label: 'Share a tip',
        excludeSemantics: true,
        // Same action, so screen readers can use it (excludeSemantics drops the child's).
        onTap: onShareTip,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onShareTip,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Figma.lavenderDark.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.add, size: 18, color: Figma.lavenderDark),
              const SizedBox(width: 4),
              Text('Share', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700)),
            ]),
          ),
        ),
      );

  Widget _eventCard(CommunityEvent e, (Color, Color) tint, DateTime now) {
    final days = DateTime(e.startsAt.year, e.startsAt.month, e.startsAt.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final when = e.sample
        ? 'Sample'
        : e.pending
            ? 'In review'
            : days <= 0
                ? 'Today'
                : days == 1
                    ? 'Tomorrow'
                    : 'In $days days';
    return Semantics(
      button: true,
      label: '${e.title}, ${shortDate(e.startsAt)}, ${e.place}. Opens Events.',
      excludeSemantics: true,
      // Same action, so screen readers can use it (excludeSemantics drops the child's).
      onTap: () => onOpenSection(3),
      child: Material(
        color: tint.$1,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onOpenSection(3),
          child: Container(
            width: 224,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                  child: Icon(eventIcon(e.title), color: tint.$2, size: 22),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Text(when, style: Figma.body(12, color: tint.$2, weight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),
              Text(e.title, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
              const Spacer(),
              Row(children: [
                const Icon(Icons.calendar_today_outlined, size: 14, color: Figma.inkSoft),
                const SizedBox(width: 4),
                Expanded(child: Text('${shortDate(e.startsAt)}, ${shortTime(e.startsAt)}', style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 14, color: Figma.inkSoft),
                const SizedBox(width: 4),
                Expanded(child: Text(e.place, style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _initiativeCard(BuildContext context, (String, String, String, IconData) item, (Color, Color) tint) {
    final (decision, title, body, icon) = item;
    return Semantics(
      button: true,
      label: '$title. $body Opens the map.',
      excludeSemantics: true,
      // Same action, so screen readers can use it (excludeSemantics drops the child's).
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(decision: decision))),
      child: Material(
        color: tint.$1,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(decision: decision))),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: tint.$2.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Icon(icon, color: tint.$2, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  LinesText(body, style: Figma.body(14).copyWith(height: 1.3)),
                ]),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.map_outlined, size: 18, color: Figma.ink),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// `main`'s purple "Join the Movement" banner, with real counts.
  Widget _joinBanner(int events, int tips, int free) {
    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Text(value, style: Figma.heading(22, color: Colors.white, weight: FontWeight.w700)),
              Text(label, style: Figma.body(13, color: Colors.white), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        );
    Widget button(String label, IconData icon, VoidCallback onTap) => Expanded(
          child: SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Figma.lavenderDark,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: Icon(icon, size: 18),
              label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700))),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: Figma.heroGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Figma.lavenderDark.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.favorite_outline, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 14),
        Text('Join the movement', style: Figma.heading(26, color: Colors.white, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'Share what you know, bring people together, and give clothes a second life. Every small action counts!',
          textAlign: TextAlign.center,
          style: Figma.body(15, color: Colors.white).copyWith(height: 1.4),
        ),
        const SizedBox(height: 18),
        Row(children: [
          stat('$events', events == 1 ? 'Event' : 'Events'),
          const SizedBox(width: 10),
          stat('$tips', tips == 1 ? 'Tip' : 'Tips'),
          const SizedBox(width: 10),
          stat('$free', free == 1 ? 'Free item' : 'Free items'),
        ]),
        const SizedBox(height: 18),
        Text('Get involved', style: Figma.body(15, color: Colors.white, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(children: [
          button('Share a tip', Icons.edit_outlined, onShareTip),
          const SizedBox(width: 10),
          button('Submit event', Icons.add, onSubmitEvent),
        ]),
      ]),
    );
  }
}
