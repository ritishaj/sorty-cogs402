import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/screens/community_feed.dart';
import 'package:sorty/screens/community_hub.dart';
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// One line under each tab, in tab order.
const List<String> communityTabHelp = [
  'The types of item that sample organizations are looking for. Matches don’t check their other requirements.',
  'Free items people are giving away. Claiming isn’t a swap: you pick a hub for pick-up.',
  'Items you’ve claimed and the pick-up hub you chose.',
];

/// Community, laid out like `main`'s Community page: a Hub with events, tips,
/// local initiatives and ways to get involved, then Items, Tips and Events.
/// Wishlists and sample listings are mock data for the user-testing walkthrough. Only organizations post wishlists; an
/// organization's own wishlist is saved to its profile.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.user, this.listings, this.posts = const CommunityPosts()});
  final AppUser user;

  /// Tests pass their own listings; the app reads the live ones.
  final Stream<List<SortRecord>>? listings;

  /// Tips and events. Tests pass a fake.
  final CommunityPosts posts;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _tab = 0; // 0 = wanted, 1 = up for grabs, 2 = my claims
  int _section = 0; // 0 = hub, 1 = items (the three tabs above), 2 = tips, 3 = events
  /// Opened the first time each section is shown.
  Stream<List<Tip>>? _tips;
  Stream<List<CommunityEvent>>? _events;
  late List<String> _wishlist = widget.user.wishlist;

  /// Asked for only when the Wanted list is first shown.
  LatLng? _here;

  /// Up for grabs search and filters.
  String _search = '';
  String? _type;
  String? _sizeFilter;
  String? _colourFilter;

  bool _wanted(List<String?> words, String? type, String? size, String? colour) {
    final q = _search.trim().toLowerCase();
    return (q.isEmpty || words.any((w) => w != null && w.toLowerCase().contains(q))) &&
        (_type == null || type == _type) &&
        (_sizeFilter == null || size == _sizeFilter) &&
        (_colourFilter == null || colour == _colourFilter);
  }

  Widget _filter(String label, List<String> choices, String? value, ValueChanged<String?> onChanged) => Expanded(
        child: DropdownButtonFormField<String?>(
          initialValue: value,
          isExpanded: true,
          decoration: softInput(label).copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
          style: Figma.body(14, color: Figma.ink),
          items: [
            DropdownMenuItem(value: null, child: Text(label, style: Figma.body(14, color: Figma.muted), overflow: TextOverflow.ellipsis)),
            for (final c in choices) DropdownMenuItem(value: c, child: Text(c, style: Figma.body(14, color: Figma.ink), overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => onChanged(v)),
        ),
      );

  bool _askedLocation = false;

  void _locate() {
    if (_askedLocation) return;
    _askedLocation = true;
    LocationService.current().then((p) {
      if (mounted && p != null) setState(() => _here = p);
    });
  }

  /// Sample posts claimed this session: title → pick-up hub.
  final Map<String, String> _claimed = {};
  late final Stream<List<SortRecord>> _listings = widget.listings ?? SortService.listedSortRecords();

  @override
  void didUpdateWidget(CommunityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) _wishlist = widget.user.wishlist;
  }

  Future<void> _editWishlist() async {
    final selected = Set<String>.from(_wishlist);
    final saved = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('What can you use?', style: Figma.heading(24)),
              const SizedBox(height: 4),
              Text('Saved to your profile. In this demo, it isn’t used for matching yet.', style: Figma.body(14)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: itemTypes.map((t) {
                  final on = selected.contains(t);
                  return FilterChip(
                    label: Text(t),
                    selected: on,
                    onSelected: (_) => setSheet(() => on ? selected.remove(t) : selected.add(t)),
                    labelStyle: Figma.body(14, color: Figma.ink),
                    selectedColor: Figma.pink,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: on ? Figma.lavenderDark : const Color(0xFFE2DDE6)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, itemTypes.where(selected.contains).toList()),
                  style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text('Save wishlist', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (saved == null) return;
    setState(() => _wishlist = saved);
    final ok = await UserService.saveWishlist(widget.user.uid, saved);
    if (!mounted) return;
    if (ok) {
      MainNavigation.navigationKey.currentState?.refreshUserData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t save your wishlist.')));
    }
  }

  Future<String?> _pickHub() {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pick it up at a hub', style: Figma.heading(22)),
            const SizedBox(height: 4),
            Text('The owner is meant to drop it off here, but this demo doesn’t notify them yet. You never share an address.', style: Figma.body(14)),
            const SizedBox(height: 8),
            for (final h in demoHubs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.storefront_outlined, color: Figma.ink),
                title: Text(h, style: Figma.body(15, color: Figma.ink)),
                onTap: () => Navigator.pop(ctx, h),
              ),
          ]),
        ),
      ),
    );
  }

  Future<void> _claimSample(CommunityListing listing) async {
    final hub = await _pickHub();
    if (hub == null || !mounted) return;
    setState(() => _claimed[listing.title] = hub);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Claimed! Pick it up at $hub')));
  }

  Future<void> _claimReal(SortRecord r) async {
    final hub = await _pickHub();
    if (hub == null || !mounted) return;
    final ok = await SortService.claimListing(r.id, hub);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Claimed! Pick it up at $hub' : 'Someone else already claimed this one.'),
    ));
  }

  Future<void> _cancelClaim({required String title, required String hub, required Future<bool> Function() cancel}) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Cancel this claim?', style: Figma.heading(22)),
        content: Text('$title goes back up for grabs, and you won’t pick it up at $hub.', style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Keep it', style: Figma.body(15, color: Figma.ink))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('Cancel claim', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await cancel();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Claim cancelled. It’s back up for grabs.' : 'Couldn’t cancel. Check your connection.'),
    ));
  }

  void _cancelReal(SortRecord r) => _cancelClaim(
        title: r.itemType ?? 'This item',
        hub: r.claimHub ?? 'the partner hub',
        cancel: () => SortService.cancelClaim(r.id),
      );

  void _cancelSample(CommunityListing l) => _cancelClaim(
        title: l.title,
        hub: _claimed[l.title] ?? 'the partner hub',
        cancel: () async {
          setState(() => _claimed.remove(l.title));
          return true;
        },
      );

  /// "My claims": everything this person has claimed, with a cancel button.
  Widget _myClaims(List<SortRecord> real, String uid) {
    final mine = real.where((r) => r.claimedBy == uid).toList();
    final samples = demoListings.where((l) => _claimed.containsKey(l.title)).toList();
    if (mine.isEmpty && samples.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Text('Nothing claimed yet. Claim something in Up for grabs and it shows up here.', style: Figma.body(15), textAlign: TextAlign.center),
      );
    }
    Widget row(Widget photo, String title, String hub, VoidCallback onCancel) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
          decoration: softCardDecoration(radius: 16),
          child: Row(children: [
            SizedBox(width: 56, height: 56, child: photo),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
                Text('Pick up at $hub', style: Figma.body(13)),
              ]),
            ),
            TextButton(onPressed: onCancel, child: Text('Cancel', style: Figma.body(14, color: Figma.orangeText, weight: FontWeight.w600))),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final r in mine) row(GarmentPhoto(url: r.frontUrl, radius: 12), r.itemType ?? 'Item', r.claimHub ?? 'a partner hub', () => _cancelReal(r)),
      for (final l in samples)
        row(
          l.image != null
              ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(l.image!, fit: BoxFit.cover))
              : const GarmentPhoto(radius: 12),
          l.title,
          _claimed[l.title]!,
          () => _cancelSample(l),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final uid = widget.user.uid;
    void shareTip() => showShareTipSheet(context, posts: widget.posts, uid: uid, profileName: widget.user.name);
    void submitEvent() => showSubmitEventSheet(context, posts: widget.posts, uid: uid);
    return Scaffold(
      backgroundColor: Figma.page,
      floatingActionButton: switch (_section) {
        2 => FloatingActionButton.extended(
            onPressed: shareTip,
            backgroundColor: Figma.lavenderDark,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit_outlined),
            label: Text('Share a tip', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
          ),
        3 => FloatingActionButton.extended(
            onPressed: submitEvent,
            backgroundColor: Figma.lavenderDark,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: Text('Submit event', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
          ),
        _ => null,
      },
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // `main`'s header: title and line on the left, a badge on the right.
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, child: Text('Community', style: Figma.heading(30, weight: FontWeight.w700))),
                  const SizedBox(height: 4),
                  Text('Connect, share and find a home for your clothes.', style: Figma.body(15)),
                ]),
              ),
              const SizedBox(width: 8),
              const IconBadge(Icons.groups_outlined, size: 46),
              ProfileAvatar(user: widget.user),
            ]),
            const SizedBox(height: 14),
            SectionTabs(labels: const ['Hub', 'Items', 'Tips', 'Events'], selected: _section, onSelected: (i) => setState(() => _section = i)),
            if (_section == 0) ...[
              const SizedBox(height: 20),
              CommunityHub(
                tips: _tips ??= widget.posts.tips(uid),
                events: _events ??= widget.posts.events(uid),
                listings: _listings,
                uid: uid,
                posts: widget.posts,
                onShareTip: shareTip,
                onSubmitEvent: submitEvent,
                onOpenSection: (i) => setState(() => _section = i),
              ),
            ] else if (_section == 2) ...[
              const SizedBox(height: 16),
              TipsSection(stream: _tips ??= widget.posts.tips(uid), uid: uid, posts: widget.posts),
            ] else if (_section == 3) ...[
              const SizedBox(height: 16),
              EventsSection(stream: _events ??= widget.posts.events(uid), uid: uid, posts: widget.posts),
            ] else ...[
              if (widget.user.isOrganization) ...[
                const SizedBox(height: 18),
                _myWishlist(),
              ],
              const SizedBox(height: 20),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Wanted')),
                  ButtonSegment(value: 1, label: Text('Up for grabs')),
                  ButtonSegment(value: 2, label: Text('My claims')),
                ],
                selected: {_tab},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _tab = s.first),
                style: SegmentedButton.styleFrom(
                  backgroundColor: Colors.white,
                  selectedBackgroundColor: Figma.lavenderDark,
                  selectedForegroundColor: Colors.white,
                  foregroundColor: Figma.inkSoft,
                  side: const BorderSide(color: Figma.outline),
                  textStyle: Figma.body(15, weight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 10),
              Text(communityTabHelp[_tab], style: Figma.body(14)),
              const SizedBox(height: 14),
              if (_tab == 0) ...[
                ...demoWishlists.map(_wishlistTile),
                const SizedBox(height: 12),
                Text('These are sample entries for this demo.', style: Figma.body(12, color: Figma.muted), textAlign: TextAlign.center),
              ] else if (_tab == 1)
                _upForGrabs()
              else
                StreamBuilder<List<SortRecord>>(
                  stream: _listings,
                  builder: (context, snapshot) => _myClaims(snapshot.data ?? const [], widget.user.uid),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _myWishlist() {
    return Material(
      color: Figma.peach,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _editWishlist,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Your organization’s wishlist', style: Figma.heading(21)),
                const SizedBox(height: 4),
                Text(
                  _wishlist.isEmpty ? 'Tell people what your organization can use.' : _wishlist.join(' · '),
                  style: Figma.body(14),
                ),
              ]),
            ),
            Icon(_wishlist.isEmpty ? Icons.add_circle_outline : Icons.edit_outlined, size: 32, color: Figma.ink),
          ]),
        ),
      ),
    );
  }

  /// Sample community groups only have a neighbourhood, so they're searched
  /// by name and area instead of a pinned point.
  void _directions(DropOffLocation place) {
    final sample = place.address.contains('(sample organization)');
    final destination = sample
        ? '${place.address.replaceAll(' (sample organization)', '')}, Vancouver BC'
        : '${place.position.latitude},${place.position.longitude}';
    launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination}),
      mode: LaunchMode.externalApplication,
    );
  }

  Widget _wishlistTile(WishlistEntry w) {
    final place = orgLocation(w.who);
    _locate();
    // Sample community groups only have a neighbourhood, so no distance.
    final away = place == null || place.address.contains('(sample organization)') ? null : LocationService.away(_here, place.position);
    final tint = communityTints[demoWishlists.indexOf(w).abs() % communityTints.length];
    // Stacked top to bottom: who, what they want, where. Nothing hangs off a
    // tall left column, so short and long cards read the same way.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: Figma.card(tint.$1, radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.storefront_outlined, color: tint.$2, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(w.who, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('Sample · ${w.profileType}', style: Figma.body(12, color: Figma.inkSoft), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Looking for', style: Figma.body(12, color: tint.$2, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(w.wants, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
          ]),
        ),
        if (place != null) ...[
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, box) {
            final address = Row(children: [
              const Icon(Icons.location_on_outlined, size: 16, color: Figma.inkSoft),
              const SizedBox(width: 4),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: place.address),
                    if (away != null) TextSpan(text: ' · $away', style: Figma.body(13, color: Figma.lavenderDark, weight: FontWeight.w700)),
                  ]),
                  style: Figma.body(13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]);
            final directions = TextButton.icon(
              onPressed: () => _directions(place),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(48, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: const Icon(Icons.directions_outlined, size: 18, color: Figma.lavenderDark),
              label: Text('Get directions', style: Figma.body(13, color: Figma.lavenderDark, weight: FontWeight.w700)),
            );
            // Side by side when there's room; on narrow phones the button
            // goes underneath so the address and distance aren't cut short.
            if (box.maxWidth >= 300) return Row(children: [Expanded(child: address), const SizedBox(width: 8), directions]);
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [address, const SizedBox(height: 8), directions]);
          }),
        ],
      ]),
    );
  }

  Widget _upForGrabs() {
    final uid = widget.user.uid;
    return StreamBuilder<List<SortRecord>>(
      stream: _listings,
      builder: (context, snapshot) {
        // Finished items leave the board; claims on them stay in My claims.
        final board = (snapshot.data ?? const <SortRecord>[]).where((r) => r.onBoard).toList();
        final real = board.where((r) => _wanted([r.itemType, r.colour, r.size, r.brand], r.itemType, r.size, r.colour)).toList();
        final samples = demoListings.where((l) => _wanted([l.title, l.itemType, l.colour, l.size], l.itemType, l.size, l.colour)).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: softInput('Search up for grabs', icon: Icons.search_rounded),
          ),
          const SizedBox(height: 8),
          Row(children: [
            _filter('Type', itemTypes, _type, (v) => _type = v),
            const SizedBox(width: 6),
            _filter('Size', sizeChoices, _sizeFilter, (v) => _sizeFilter = v),
            const SizedBox(width: 6),
            _filter('Colour', colourChoices, _colourFilter, (v) => _colourFilter = v),
          ]),
          const SizedBox(height: 12),
          if (real.isEmpty && samples.isEmpty)
            Text('Nothing matches. Try clearing the search or a filter.', style: Figma.body(14), textAlign: TextAlign.center),
          if (snapshot.connectionState == ConnectionState.waiting && real.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator(color: Figma.lavenderDark)),
            ),
          for (final r in real)
            _grabCard(
              photo: GarmentPhoto(url: r.frontUrl),
              title: r.itemType ?? 'Item',
              tags: [
                if (r.itemType != null) r.itemType!,
                if (r.size != null) 'Size ${r.size}',
                if (r.colour != null) r.colour!,
                DecisionService.conditionLabel(r.conditionScore),
                'Sorty says: ${r.recommendation}',
              ],
              wantedBy: matchWishlists(r.itemType, r.recommendation).length,
              posted: SortRecord.ago(r.createdAt),
              claimed: r.isClaimed,
              mine: r.userId == uid,
              onClaim: () => _claimReal(r),
              onCancel: r.claimedBy == uid ? () => _cancelReal(r) : null,
              onTap: r.userId == uid ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortDetailScreen(record: r))) : null,
            ),
          if (board.isEmpty && snapshot.connectionState != ConnectionState.waiting)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'No one has posted yet. Items appear here when someone offers them after sorting.',
                style: Figma.body(14),
                textAlign: TextAlign.center,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: Text('Sample posts', style: Figma.body(13, color: Figma.muted, weight: FontWeight.w600)),
          ),
          for (final l in samples)
            _grabCard(
              photo:
                  l.image != null ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset(l.image!, fit: BoxFit.cover)) : const GarmentPhoto(),
              title: l.title,
              tags: [l.itemType, 'Size ${l.size}', l.colour, l.condition, 'Sorty says: ${l.recommendation}'],
              wantedBy: l.wantedBy,
              posted: l.postedAgo,
              claimed: _claimed.containsKey(l.title),
              mine: false,
              onClaim: () => _claimSample(l),
              onCancel: () => _cancelSample(l),
            ),
        ]);
      },
    );
  }

  Widget _grabCard({
    required Widget photo,
    required String title,
    required List<String> tags,
    required int wantedBy,
    required String posted,
    required bool claimed,
    required bool mine,
    required VoidCallback onClaim,
    VoidCallback? onCancel,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: softCardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AspectRatio(aspectRatio: 4 / 3, child: Padding(padding: const EdgeInsets.all(8), child: photo)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(title, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700))),
                  Text(posted, style: Figma.body(12, color: Figma.muted)),
                ]),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final tag in tags)
                    TagChip(tag),
                ]),
                const SizedBox(height: 10),
                if (wantedBy > 0) ...[
                  Row(children: [
                    const Icon(Icons.favorite_rounded, size: 16, color: Figma.lavenderDark),
                    const SizedBox(width: 4),
                    Expanded(child: Text(wantedLabel(wantedBy), style: Figma.body(13, color: Figma.ink))),
                  ]),
                  const SizedBox(height: 6),
                ],
                Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  if (claimed && onCancel != null) ...[
                    Text('Claimed by you ✓', style: Figma.body(14, color: Figma.greenText, weight: FontWeight.w600)),
                    TextButton(onPressed: onCancel, child: Text('Cancel', style: Figma.body(14, color: Figma.orangeText, weight: FontWeight.w600))),
                  ] else if (claimed)
                    Text('Claimed ✓', style: Figma.body(14, color: Figma.greenText, weight: FontWeight.w600))
                  else if (mine)
                    Text('Your item', style: Figma.body(14, color: Figma.muted, weight: FontWeight.w600))
                  else
                    FilledButton(
                      onPressed: onClaim,
                      style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark),
                      child: Text('Claim', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
                    ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
