import 'package:flutter/material.dart';
import 'dart:async';

import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/clear_out.dart' show shortDate;
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/models/swap_request.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/screens/chat.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/claim_service.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/services/profile_service.dart';
import 'package:sorty/screens/public_profile.dart';
import 'package:sorty/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/services/replay_latest.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/screens/community_feed.dart';
import 'package:sorty/screens/community_hub.dart';
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/celebration.dart';

/// One line under each tab, in tab order.
const List<String> communityTabHelp = [
  'The types of item that sample organizations are looking for. Matches don’t check their other requirements.',
  'Free items people are giving away. Claiming isn’t a swap: you pick a hub for pick-up.',
  'Items you’ve claimed, your handover code and what happens next.',
];

/// Community, laid out like `main`'s Community page: a Hub with events, tips,
/// local initiatives and ways to get involved, then Items, Tips and Events.
/// Wishlists and sample listings are mock data for the user-testing walkthrough. Only organizations post wishlists; an
/// organization's own wishlist is saved to its profile.
class CommunityScreen extends StatefulWidget {
  /// Set to true to jump to Items > Swaps (Home's "Find a swap").
  static final ValueNotifier<bool> openSwaps = ValueNotifier(false);

  const CommunityScreen({super.key, required this.user, this.listings, this.posts = const CommunityPosts(), this.claims = const ClaimService(), this.profiles = const ProfileService(), this.chats = const ChatService()});
  final AppUser user;

  /// Tests pass their own listings; the app reads the live ones.
  final Stream<List<SortRecord>>? listings;

  /// Tips and events. Tests pass a fake.
  final CommunityPosts posts;

  /// Claims and handovers. Tests pass a fake.
  final ClaimService claims;

  /// Listers' public profiles. Tests pass a fake.
  final ProfileService profiles;

  /// Messages. Tests pass a fake.
  final ChatService chats;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _tab = 0; // 0 = needed ("Wanted" was misread, P7), 1 = up for grabs, 2 = my claims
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

  /// This person's chats: for the unread badge and who they blocked.
  List<Chat> _chatList = const [];
  StreamSubscription<List<Chat>>? _chatSub;

  @override
  void initState() {
    super.initState();
    CommunityScreen.openSwaps.addListener(_showSwaps);
    _showSwaps();
    _chatSub = widget.chats.chats(widget.user.uid).listen((c) {
      if (mounted) setState(() => _chatList = c);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    CommunityScreen.openSwaps.removeListener(_showSwaps);
    super.dispose();
  }

  void _showSwaps() {
    if (!CommunityScreen.openSwaps.value) return;
    CommunityScreen.openSwaps.value = false;
    if (mounted) setState(() {
      _section = 1;
      _tab = 1;
    });
  }

  Set<String> get _blocked => ChatService.blockedBy(widget.user.uid, _chatList);

  void _message(String other, {String? itemId, String? itemTitle}) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(me: widget.user.uid, other: other, itemId: itemId, itemTitle: itemTitle, chats: widget.chats, profiles: widget.profiles),
        ),
      );

  /// Listers' public profiles, looked up once each.
  final Map<String, Future<PublicProfile?>> _listers = {};
  Future<PublicProfile?> _profileOf(String uid) => _listers[uid] ??= widget.profiles.get(uid);

  void _openProfile(String uid) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PublicProfileScreen(
            uid: uid,
            listings: _listings,
            profiles: widget.profiles,
            onMessage: uid == widget.user.uid || _blocked.contains(uid) ? null : () => _message(uid),
          ),
        ),
      );

  /// Who listed it: their public profile, or "A Sorty member".
  Widget _lister(SortRecord r) {
    if (r.userId == widget.user.uid) {
      return Text('Listed by you', style: Figma.body(13, color: Figma.muted, weight: FontWeight.w600));
    }
    return FutureBuilder<PublicProfile?>(
      future: _profileOf(r.userId),
      builder: (context, snap) {
        final p = snap.data;
        final name = p?.name ?? PublicProfile.anonymous;
        // Its own node: otherwise it merges into the card and loses its tap.
        return Semantics(
          container: true,
          button: true,
          label: 'Listed by $name. See their profile and items.',
          onTap: () => _openProfile(r.userId),
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _openProfile(r.userId),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                PersonAvatar(profile: p, size: 28),
                const SizedBox(width: 8),
                Expanded(child: Text(name, style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                Text('Their items', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w700)),
                const Icon(Icons.chevron_right_rounded, size: 18, color: Figma.forest),
              ]),
            ),
          ),
        );
      },
    );
  }

  /// Handover codes already looked up: item id → code.
  final Map<String, String> _codes = {};

  /// Sample posts claimed this session: title → pick-up hub.
  final Map<String, String> _claimed = {};
  // Shared by the board, My claims and the profiles opened from here, so each
  // gets the current items at once (see replayLatest).
  late final Stream<List<SortRecord>> _listings = widget.listings ?? replayLatest(SortService.listedSortRecords());
  /// Your own items, to offer back in a swap. Tests pass their items as listings.
  late final Stream<List<SortRecord>> _myItems = widget.listings ?? SortService.userSortRecords(widget.user.uid);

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
                    selectedColor: Figma.lime,
                    backgroundColor: Colors.white,
                    side: Figma.chipSide(on),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, itemTypes.where(selected.contains).toList()),
                  style: FilledButton.styleFrom(backgroundColor: Figma.forest, padding: const EdgeInsets.symmetric(vertical: 14)),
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

  /// "Request swap": what you'd offer back (optional), a note, and the hub.
  Future<({String hub, SortRecord? offer, String note})?> _requestSheet(String title, String ownerName) {
    final uid = widget.user.uid;
    final note = TextEditingController();
    SortRecord? offer;
    var hub = demoHubs.first;
    return showModalBottomSheet<({String hub, SortRecord? offer, String note})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Request a swap', style: Figma.heading(22)),
                const SizedBox(height: 4),
                Text('Ask $ownerName for “$title”. They choose who it goes to, and you’ll see their answer in My swaps.', style: Figma.body(14)),
                const SizedBox(height: 14),
                Text('Offer something back? (optional)', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                StreamBuilder<List<SortRecord>>(
                  stream: _myItems,
                  builder: (_, snap) {
                    // Only your items marked Open to swap.
                    final mine = (snap.data ?? const <SortRecord>[]).where((r) => r.userId == uid && r.onBoard && !r.isClaimed).toList();
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      ChoiceChip(
                        label: const Text('Nothing, just asking'),
                        selected: offer == null,
                        showCheckmark: false,
                        onSelected: (_) => setSheet(() => offer = null),
                        selectedColor: Figma.lime,
                        backgroundColor: Colors.white,
                        side: Figma.chipSide(offer == null),
                      ),
                      for (final m in mine)
                        ChoiceChip(
                          label: Text(m.title),
                          selected: offer?.id == m.id,
                          showCheckmark: false,
                          onSelected: (_) => setSheet(() => offer = m),
                          selectedColor: Figma.lime,
                          backgroundColor: Colors.white,
                          side: Figma.chipSide(offer?.id == m.id),
                        ),
                    ]),
                    if (mine.isEmpty && snap.connectionState != ConnectionState.waiting)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('Only items marked Open to swap can be offered. Turn it on from the item in My clothes.', style: Figma.body(13)),
                      ),
                    ]);
                  },
                ),
                const SizedBox(height: 14),
                TextField(controller: note, maxLength: 140, decoration: softInput('Say hi (optional)', icon: Icons.chat_bubble_outline_rounded)),
                Text('Hand over at a hub', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
                Text('No addresses shared. Once they say yes you get a handover code.', style: Figma.body(13)),
                for (final h in demoHubs)
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(hub == h ? Icons.radio_button_checked : Icons.radio_button_off, color: hub == h ? Figma.forest : Figma.muted),
                      title: Text(h, style: Figma.body(15, color: Figma.ink)),
                      onTap: () => setSheet(() => hub = h),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx, (hub: hub, offer: offer, note: note.text.trim())),
                    style: primaryButton(),
                    child: Text('Send request', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  /// Sample members always say yes, so the whole swap can be tried.
  Future<void> _claimSample(CommunityListing listing) async {
    final asked = await _requestSheet(listing.title, listing.owner);
    if (asked == null || !mounted) return;
    setState(() => _claimed[listing.title] = asked.hub);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${listing.owner} said yes to your swap! (sample post) It’s in My swaps.')));
  }

  Future<void> _claimReal(SortRecord r) async {
    final owner = (await _profileOf(r.userId).catchError((_) => null))?.name ?? 'the owner';
    if (!mounted) return;
    final asked = await _requestSheet(r.title, PublicProfile.firstName(owner));
    if (asked == null || !mounted) return;
    final ok = await widget.claims.requestSwap(
      r.id,
      SwapRequest(from: widget.user.uid, hub: asked.hub, offerId: asked.offer?.id, offerTitle: asked.offer?.title, note: asked.note),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Request sent. You’ll see their answer in My swaps.' : 'Couldn’t send. Check your connection.'),
    ));
  }

  Future<void> _withdraw(SortRecord r) async {
    final ok = await widget.claims.withdrawRequest(r.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Request withdrawn.' : 'Couldn’t withdraw. Check your connection.')));
  }

  Future<void> _cancelClaim({required String title, required String hub, required Future<bool> Function() cancel}) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Cancel this swap?', style: Figma.heading(22)),
        content: Text('$title goes back to being open to swap, and you won’t pick it up at $hub.', style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Keep it', style: Figma.body(15, color: Figma.ink))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('Cancel swap', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await cancel();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Swap cancelled. It’s open to swap again.' : 'Couldn’t cancel. Check your connection.'),
    ));
  }

  void _cancelReal(SortRecord r) => _cancelClaim(
        title: r.itemType ?? 'This item',
        hub: r.claimHub ?? 'the partner hub',
        cancel: () => widget.claims.cancel(r.id),
      );

  void _cancelSample(CommunityListing l) => _cancelClaim(
        title: l.title,
        hub: _claimed[l.title] ?? 'the partner hub',
        cancel: () async {
          setState(() => _claimed.remove(l.title));
          return true;
        },
      );

  Future<void> _pickedUp(SortRecord r) async {
    final ok = await widget.claims.pickedUp(r.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Enjoy it! The owner sees it’s been handed over.' : 'Couldn’t save. Check your connection.'),
    ));
    if (ok) celebrate(context, [Finished(decision: 'SwapIn', itemType: r.itemType)]);
  }

  Widget _messageOwner(SortRecord r) => _blocked.contains(r.userId)
      ? const SizedBox.shrink()
      : TextButton.icon(
          onPressed: () => _message(r.userId, itemId: r.id, itemTitle: r.itemType),
          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Figma.forest),
          label: Text('Message owner', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w600)),
        );

  /// Who posted a sample: a made-up member, labelled as one.
  Widget _sampleOwner(CommunityListing l) => Semantics(
        container: true,
        button: true,
        label: 'Posted by ${l.owner}, a sample member. See their profile.',
        onTap: () => _showSampleOwner(l),
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showSampleOwner(l),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              CircleAvatar(radius: 14, backgroundColor: Figma.limeSoft, child: Text(l.owner[0], style: Figma.body(13, color: Figma.forest, weight: FontWeight.w800))),
              const SizedBox(width: 8),
              Expanded(child: Text('${l.owner} · sample member', style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text('Profile', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w700)),
              const Icon(Icons.chevron_right_rounded, size: 18, color: Figma.forest),
            ]),
          ),
        ),
      );

  Widget _sampleMessage(CommunityListing l) => TextButton.icon(
        onPressed: () => _showSampleOwner(l),
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Figma.forest),
        label: Text('Message owner', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w600)),
      );

  /// A sample member's profile. Messages can't go anywhere, so it says so.
  void _showSampleOwner(CommunityListing l) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: Colors.white,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 26, backgroundColor: Figma.limeSoft, child: Text(l.owner[0], style: Figma.heading(22, color: Figma.forest))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.owner, style: Figma.heading(22)),
                    Text('Sample member · Individual', style: Figma.body(14)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Text('Open to swap: ${l.title}', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: Figma.surface(Figma.limeSoft, radius: 14),
                child: Text(
                  'This is a sample post, so ${l.owner} isn’t a real person and messages won’t reach anyone. '
                  'On a real post you can see the owner’s profile and message them here.',
                  style: Figma.body(14, color: Figma.ink),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: primaryButton(),
                  child: Text('Got it', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ),
      );

  /// The code for one claim, looked up once.
  Widget _code(String sortId) {
    final known = _codes[sortId];
    if (known != null) return _codeBox(known);
    return FutureBuilder<String?>(
      future: widget.claims.code(sortId),
      builder: (context, snap) {
        final code = snap.data;
        if (code != null) _codes[sortId] = code;
        return _codeBox(code ?? '······');
      },
    );
  }

  Widget _codeBox(String code) => Semantics(
        label: 'Handover code ${code.split('').join(' ')}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Figma.limeSoft, borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Code', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w600)),
            const SizedBox(width: 8),
            Text(code, style: Figma.heading(20, color: Figma.ink, weight: FontWeight.w700).copyWith(letterSpacing: 2)),
          ]),
        ),
      );

  /// "My claims": each claim with its handover code and next step.
  Widget _myClaims(List<SortRecord> real, String uid) {
    final mine = real.where((r) => r.claimedBy == uid).toList();
    final asked = real.where((r) => r.claimedBy != uid && r.swapRequests[uid] != null && r.swapRequests[uid]!.status != SwapRequest.accepted).toList();
    final samples = demoListings.where((l) => _claimed.containsKey(l.title)).toList();
    if (mine.isEmpty && samples.isEmpty && asked.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Text('No swaps yet. Request one in Swaps and it shows up here.', style: Figma.body(15), textAlign: TextAlign.center),
      );
    }
    Widget card({required Widget photo, required String title, required String hub, required String status, Color statusColor = Figma.inkSoft, Widget? owner, Widget? code, List<Widget> actions = const []}) =>
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: softCardDecoration(radius: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              SizedBox(width: 56, height: 56, child: photo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('Pick up at $hub', style: Figma.body(13), maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]),
            if (owner != null) ...[const SizedBox(height: 6), owner],
            const SizedBox(height: 10),
            Text(status, style: Figma.body(14, color: statusColor, weight: FontWeight.w600)),
            if (code != null || actions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [if (code != null) code, ...actions]),
            ],
          ]),
        );
    Widget cancel(VoidCallback onTap) =>
        TextButton(onPressed: onTap, child: Text('Cancel swap', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600)));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final r in asked)
        if (r.swapRequests[uid]!.isPending && !r.isClaimed)
          card(
            photo: GarmentPhoto(url: r.frontUrl, radius: 12),
            title: r.title,
            hub: r.swapRequests[uid]!.hub,
            status: 'Requested. Waiting for the owner to say yes.',
            owner: _lister(r),
            actions: [
              _messageOwner(r),
              TextButton(onPressed: () => _withdraw(r), child: Text('Withdraw', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600))),
            ],
          )
        else
          card(
            photo: GarmentPhoto(url: r.frontUrl, radius: 12),
            title: r.title,
            hub: r.swapRequests[uid]!.hub,
            status: r.isClaimed ? 'They swapped with someone else this time.' : 'They said no thanks this time.',
            owner: _lister(r),
            actions: [
              TextButton(onPressed: () => _withdraw(r), child: Text('Dismiss', style: Figma.body(14, color: Figma.inkSoft, weight: FontWeight.w600))),
            ],
          ),
      for (final r in mine)
        switch (ClaimService.stage(r)) {
          HandoverStage.readyAtHub => card(
              photo: GarmentPhoto(url: r.frontUrl, radius: 12),
              title: r.title,
              hub: r.claimHub ?? 'a partner hub',
              status: 'Ready at the hub. Give your code, then tell us you have it.',
              statusColor: Figma.leafText,
              owner: _lister(r),
              code: _code(r.id),
              actions: [
                _messageOwner(r),
                FilledButton(
                  onPressed: () => _pickedUp(r),
                  style: FilledButton.styleFrom(backgroundColor: Figma.forest),
                  child: Text('I picked it up', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
                ),
              ],
            ),
          HandoverStage.done => card(
              photo: GarmentPhoto(url: r.frontUrl, radius: 12),
              title: r.title,
              hub: r.claimHub ?? 'a partner hub',
              status: 'Picked up ✓',
              statusColor: Figma.leafText,
              owner: _lister(r),
              actions: [_messageOwner(r)],
            ),
          HandoverStage.expired => card(
              photo: GarmentPhoto(url: r.frontUrl, radius: 12),
              title: r.title,
              hub: r.claimHub ?? 'a partner hub',
              status: 'Expired: not picked up within ${ClaimService.claimDays} days. It’s open to swap again.',
              owner: _lister(r),
              actions: [_messageOwner(r)],
            ),
          _ => card(
              photo: GarmentPhoto(url: r.frontUrl, radius: 12),
              title: r.title,
              hub: r.claimHub ?? 'a partner hub',
              status: r.claimExpiresAt == null
                  ? 'Waiting for the owner to drop it off.'
                  : 'Waiting for the owner to drop it off. Collect by ${shortDate(r.claimExpiresAt!)}.',
              owner: _lister(r),
              code: _code(r.id),
              actions: [_messageOwner(r), cancel(() => _cancelReal(r))],
            ),
        },
      for (final l in samples)
        card(
          photo: l.image != null
              ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(l.image!, fit: BoxFit.cover))
              : const GarmentPhoto(radius: 12),
          title: l.title,
          hub: _claimed[l.title]!,
          status: 'Sample post: no one will drop this off.',
          owner: _sampleOwner(l),
          actions: [_sampleMessage(l), cancel(() => _cancelSample(l))],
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
            backgroundColor: Figma.forest,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit_outlined),
            label: Text('Share a tip', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
          ),
        3 => FloatingActionButton.extended(
            onPressed: submitEvent,
            backgroundColor: Figma.forest,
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
              MessagesButton(me: widget.user.uid, chats: widget.chats, profiles: widget.profiles),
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
                  ButtonSegment(value: 0, label: Text('Needed')),
                  ButtonSegment(value: 1, label: Text('Swaps')),
                  ButtonSegment(value: 2, label: Text('My swaps')),
                ],
                selected: {_tab},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _tab = s.first),
                style: SegmentedButton.styleFrom(
                  backgroundColor: Colors.white,
                  selectedBackgroundColor: Figma.forest,
                  selectedForegroundColor: Colors.white,
                  foregroundColor: Figma.inkSoft,
                  side: Figma.fieldSide,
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
      color: Figma.goldSoft,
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
                    if (away != null) TextSpan(text: ' · $away', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w700)),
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
                shape: Figma.pill,
              ),
              icon: const Icon(Icons.directions_outlined, size: 18, color: Figma.forest),
              label: Text('Get directions', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w700)),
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
        // Posts from people this person blocked are hidden.
        final blocked = _blocked;
        final board = (snapshot.data ?? const <SortRecord>[]).where((r) => r.onBoard && !blocked.contains(r.userId)).toList();
        final real = board.where((r) => _wanted([r.itemType, r.colour, r.size, r.brand], r.itemType, r.size, r.colour)).toList();
        final samples = demoListings.where((l) => _wanted([l.title, l.itemType, l.colour, l.size], l.itemType, l.size, l.colour)).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Find something new-to-you from other people on Sorty. Request a swap, and offer one of yours back if you like.',
              style: Figma.body(14, color: Figma.inkSoft)),
          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: softInput('Search swaps', icon: Icons.search_rounded),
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
              child: Center(child: CircularProgressIndicator(color: Figma.forest)),
            ),
          for (final r in real)
            _grabCard(
              photo: GarmentPhoto(url: r.frontUrl),
              title: r.title,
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
              requested: r.swapRequests[uid]?.isPending == true && !r.isClaimed,
              requestCount: r.userId == uid ? r.pendingRequests.length : 0,
              onWithdraw: () => _withdraw(r),
              onClaim: () => _claimReal(r),
              onCancel: r.claimedBy == uid && r.isClaimed ? () => _cancelReal(r) : null,
              onTap: r.userId == uid ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortDetailScreen(record: r))) : null,
              lister: _lister(r),
              onMessage: r.userId == uid ? null : () => _message(r.userId, itemId: r.id, itemTitle: r.itemType),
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
              lister: _sampleOwner(l),
              onMessage: () => _showSampleOwner(l),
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
    bool requested = false,
    int requestCount = 0,
    VoidCallback? onWithdraw,
    VoidCallback? onCancel,
    VoidCallback? onTap,
    Widget? lister,
    VoidCallback? onMessage,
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
                if (lister != null) ...[lister, const SizedBox(height: 4)],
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
                    const Icon(Icons.favorite_rounded, size: 16, color: Figma.forest),
                    const SizedBox(width: 4),
                    Expanded(child: Text(wantedLabel(wantedBy), style: Figma.body(13, color: Figma.ink))),
                  ]),
                  const SizedBox(height: 6),
                ],
                Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  if (onMessage != null)
                    TextButton.icon(
                      onPressed: onMessage,
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Figma.forest),
                      label: Text('Message', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w600)),
                    ),
                  if (claimed && onCancel != null) ...[
                    Text('Swapping with you ✓', style: Figma.body(14, color: Figma.leafText, weight: FontWeight.w600)),
                    TextButton(onPressed: onCancel, child: Text('Cancel', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600))),
                  ] else if (claimed)
                    Text('Swapped ✓', style: Figma.body(14, color: Figma.leafText, weight: FontWeight.w600))
                  else if (mine)
                    Text(requestCount > 0 ? 'Your item · ${requestCount == 1 ? '1 request' : '$requestCount requests'}' : 'Your item',
                        style: Figma.body(14, color: requestCount > 0 ? Figma.forest : Figma.muted, weight: FontWeight.w600))
                  else if (requested) ...[
                    Text('Requested ✓', style: Figma.body(14, color: Figma.leafText, weight: FontWeight.w600)),
                    if (onWithdraw != null)
                      TextButton(onPressed: onWithdraw, child: Text('Withdraw', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600))),
                  ] else
                    FilledButton.icon(
                      onPressed: onClaim,
                      style: FilledButton.styleFrom(backgroundColor: Figma.forest),
                      icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                      label: Text('Request swap', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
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
