import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/profile_service.dart';
import 'package:sorty/models/swap_request.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/screens/chat.dart';
import 'package:sorty/screens/public_profile.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/claim_service.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/item_flow.dart';
import 'package:sorty/services/item_change.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/celebration.dart';

Color decisionColor(String decision) {
  switch (decision) {
    case 'Resell':
      return Figma.leafText;
    case 'Donate':
      return Figma.skyText;
    case 'Recycle':
      return Figma.goldText;
    case 'Repair':
      return Figma.coralText;
    case 'Keep':
      return Figma.lavenderText;
    default:
      return Figma.inkSoft;
  }
}

/// What the owner plans to do, in a few words: "Donate · To do".
String optionLabel(SortRecord r) {
  if (r.isLater) return 'Decide later';
  if (r.isKept) return r.keepsake ? 'Keep · keepsake' : 'Keep · wearing it';
  if (r.isRejected || r.status == 'suggested') return 'Not decided yet';
  return '${r.finalDecision} · ${r.isCompleted ? 'Done' : 'To do'}';
}

/// "+50 pts · checked in with QR", for the item's detail page.
String pointsLabel(SortRecord r) =>
    RewardsService.isCheckedIn(r) ? '+${RewardsService.pointsCheckIn} pts · checked in with QR' : '0 pts · points only come from QR check-ins';

String statusLabel(SortRecord r) {
  if (r.isRejected) return 'To do';
  if (r.isLater) return 'Decide later';
  if (r.isCompleted) return r.completedVia == 'qr' ? 'Checked in ✓' : 'Done ✓';
  if (r.isKept) return r.keepsake ? 'Keepsake' : 'Kept';
  if (r.isToDo) return 'To do';
  return 'Undecided';
}

/// Garment photo from Firebase Storage, with a placeholder while the upload
/// finishes or if there is no photo.
class GarmentPhoto extends StatelessWidget {
  const GarmentPhoto({super.key, this.url, this.radius = 16});
  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: Figma.pink,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom_outlined, size: 40, color: Figma.ink),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? placeholder
          // On the web, Storage photos can be blocked when fetched as data
          // (CORS); fall back to a plain <img> tag, which always loads.
          : kIsWeb
              ? Image.network(
                  url!,
                  fit: BoxFit.cover,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
                  errorBuilder: (_, __, ___) => placeholder,
                )
              : CachedNetworkImage(
                  imageUrl: url!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => placeholder,
                  errorWidget: (_, __, ___) => placeholder,
                ),
    );
  }
}

/// Everything the signed-in user has sorted, with photos.
class MySortsScreen extends StatefulWidget {
  const MySortsScreen({super.key, this.records});

  /// The signed-in person's items. Tests pass their own.
  final Stream<List<SortRecord>>? records;
  @override
  State<MySortsScreen> createState() => _MySortsScreenState();
}

class _MySortsScreenState extends State<MySortsScreen> {
  static const _filters = ['All', 'To do', 'Done', 'Open to swap'];
  String _filter = 'All';
  late final Stream<List<SortRecord>>? _stream = widget.records ??
      (FirebaseAuth.instance.currentUser == null ? null : SortService.userSortRecords(FirebaseAuth.instance.currentUser!.uid));

  static bool _inFilter(String filter, SortRecord r) => switch (filter) {
        'To do' => r.isOpen,
        'Done' => r.isCompleted || r.isKept,
        'Open to swap' => r.onBoard,
        _ => true,
      };

  bool _matches(SortRecord r) => _inFilter(_filter, r);

  @override
  Widget build(BuildContext context) {
    const header = Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: PageHeader('My closet', subtitle: 'Everything you’ve sorted, and where it’s at', icon: Icons.checkroom_outlined),
    );
    Widget message(String text) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          header,
          Expanded(child: Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(text, style: Figma.body(16), textAlign: TextAlign.center)))),
        ]);
    return Scaffold(
      backgroundColor: Figma.page,
      body: SafeArea(
        child: StreamBuilder<List<SortRecord>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) return message('Couldn’t load your clothes.');
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: Figma.forest));
            }
            final all = snapshot.data!.where((r) => !r.deleted).toList();
            if (all.isEmpty) return message('Nothing sorted yet. Scan your first item from the Sort tab.');
            final shown = all.where(_matches).toList();
            final bag = all.where((r) => r.inBag).length;
            final hangers = ImpactService.hangersFreed(all);
            return Column(children: [
              header,
              // Wireframe screen 9: "hangers freed up" was a liked number (P4, P5).
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: Figma.surface(Figma.limeSoft, radius: 16),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '$hangers hanger${hangers == 1 ? '' : 's'} freed up', style: Figma.body(17, color: Figma.ink, weight: FontWeight.w800)),
                      TextSpan(text: '  ·  from ${all.length} item${all.length == 1 ? '' : 's'} you sorted', style: Figma.body(14, color: Figma.inkSoft)),
                    ]),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  children: _filters.map((f) {
                    final count = all.where((r) => _inFilter(f, r)).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$f ($count)'),
                        selected: _filter == f,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = f),
                        labelStyle: Figma.body(14, color: Figma.ink, weight: FontWeight.w600),
                        selectedColor: Figma.lime,
                        backgroundColor: Colors.white,
                        side: Figma.chipSide(_filter == f),
                        shape: const StadiumBorder(),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (_filter == 'Done' && shown.any(RewardsService.isCheckedIn))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${shown.fold(0, (n, r) => n + RewardsService.itemPoints(r))} points from QR check-ins · goal bonuses are on the Rewards page',
                      style: Figma.body(13, color: Figma.ink),
                    ),
                  ),
                ),
              Expanded(
                // The bag card stays pinned above the tab bar while the
                // items scroll behind it.
                child: Stack(children: [
                  Positioned.fill(
                    child: shown.isEmpty
                        ? Center(child: Text('Nothing here yet.', style: Figma.body(15)))
                        : GridView.builder(
                            // Room under the last row so it can scroll clear of the bag card.
                            padding: EdgeInsets.fromLTRB(20, 8, 20, bag > 0 ? _bagCardHeight + 24 : 24),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.62,
                            ),
                            itemCount: shown.length,
                            itemBuilder: (_, i) => _card(shown[i]),
                          ),
                  ),
                  if (bag > 0) Positioned(left: 0, right: 0, bottom: 0, child: _bagCard(bag)),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }

  /// Roughly the pinned bag card's height with its padding, for the space
  /// left under the grid.
  static const double _bagCardHeight = 92;

  /// The clear-out bag card, pinned above the tab bar.
  Widget _bagCard(int bag) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Material(
        color: Figma.paper,
        borderRadius: BorderRadius.circular(18),
        // A shadow, so the items scrolling behind it read as behind.
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.25),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClearOutBagScreen())),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.shopping_bag_outlined, color: Figma.goldText, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your clear-out bag', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
                  Text('$bag item${bag == 1 ? '' : 's'} to drop off · plan one trip', style: Figma.body(13, color: Figma.ink)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Figma.ink),
            ]),
          ),
        ),
      ),
    );
  }

  /// A white card with the photo on top, as on `main`.
  Widget _card(SortRecord r) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: softCardDecoration(),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortDetailScreen(record: r))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Stack(fit: StackFit.expand, children: [
                  GarmentPhoto(url: r.frontUrl),
                  if (r.onBoard)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _badge(r.isClaimed ? 'Swapping' : r.pendingRequests.isNotEmpty ? '${r.pendingRequests.length} swap request${r.pendingRequests.length == 1 ? '' : 's'}' : 'Open to swap', Figma.lime),
                    ),
                  if (RewardsService.isCheckedIn(r))
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _badge('+${RewardsService.itemPoints(r)} pts', Figma.paper),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child:
                    Text(r.title, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Row(children: [
                Expanded(
                  child: Text(r.isRejected || r.isLater ? 'Undecided' : r.finalDecision,
                      style: Figma.body(14, color: decisionColor(r.isRejected || r.isLater ? '' : r.finalDecision), weight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 4),
                Text(statusLabel(r), style: Figma.body(12, color: Figma.muted), maxLines: 1),
              ]),
              Text(SortRecord.ago(r.createdAt), style: Figma.body(12, color: Figma.muted)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: Figma.body(12, color: Figma.ink, weight: FontWeight.w600)),
      );
}

/// Full details of one sorted item.
class SortDetailScreen extends StatefulWidget {
  const SortDetailScreen({super.key, required this.record, this.update = SortService.updateSortData, this.claims = const ClaimService(), this.chats = const ChatService(), this.profiles = const ProfileService()});
  final SortRecord record;

  /// Handover steps for a claimed item. Tests pass a fake.
  final ClaimService claims;

  /// Messages with the claimer. Tests pass a fake.
  final ChatService chats;

  /// Requesters' public profiles. Tests pass a fake.
  final ProfileService profiles;

  /// Saves changed fields; tests pass their own.
  final Future<bool> Function(String sortId, Map<String, dynamic> fields) update;
  @override
  State<SortDetailScreen> createState() => _SortDetailScreenState();
}

class _SortDetailScreenState extends State<SortDetailScreen> {
  late bool _listed = widget.record.listed;
  late bool _completed = widget.record.isCompleted;
  bool _saving = false;
  bool _deleting = false;

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete this item?', style: Figma.heading(22)),
        content: Text(
          [
            _completed
                ? 'Its photos and details will be removed, and it comes off your impact and points.'
                : 'Its photos and details will be removed for good.',
            if (r.isClaimed) 'Someone has claimed it for pick-up at ${r.claimHub ?? 'a partner hub'}. Deleting it cancels that.',
          ].join('\n\n'),
          style: Figma.body(15, color: Figma.ink),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: Figma.body(15, color: Figma.ink))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('Delete', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _deleting = true);
    // _completed is newer than the record if it was marked done on this screen.
    final ok = await SortService.deleteSort(r, completed: _completed);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('Item deleted')));
    } else {
      setState(() => _deleting = false);
      messenger.showSnackBar(const SnackBar(content: Text('Couldn’t delete. Check your connection.')));
    }
  }

  Future<void> _complete() async {
    if (!ItemFlow.canMarkDone(r)) return;
    final before = r;
    setState(() {
      _completed = true;
      _r = ItemChange.markedDone(before);
    });
    final ok = await SortService.recordOutcome(r.id, 'completed', {'completedVia': 'self-report'});
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _completed = false;
        _r = before;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t update. Check your connection.')));
      return;
    }
    celebrate(context, [finishedFrom(r)]);
  }

  /// The item as last saved from this screen.
  late SortRecord _r = widget.record;
  SortRecord get r => _r;

  Future<void> _droppedOff() async {
    final ok = await widget.claims.droppedOff(r.id);
    if (!mounted) return;
    if (ok) setState(() => _r = r.copyWith(claimDroppedOffAt: DateTime.now()));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Thanks! They’ll be told it’s ready to collect.' : 'Couldn’t save. Check your connection.'),
    ));
  }

  Future<void> _releaseClaim() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('End this claim?', style: Figma.heading(22)),
        content: Text('It goes back to being open to swap. If you left it at the hub, you may want to collect it.', style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Keep the claim', style: Figma.body(15, color: Figma.ink))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('End claim', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await widget.claims.release(r.id);
    if (!mounted) return;
    if (ok) {
      setState(() => _r = r.copyWith(claimedBy: null, claimHub: null, claimedAt: null, claimExpiresAt: null, claimDroppedOffAt: null));
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Claim ended. It’s open to swap again.' : 'Couldn’t save. Check your connection.'),
    ));
  }

  /// The owner's side of an Up for grabs handover.
  /// Swap requests on this item: the owner picks who gets it.
  Widget _requestsCard() {
    final requests = r.pendingRequests;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.surface(Figma.limeSoft, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.swap_horiz_rounded, color: Figma.forest),
          const SizedBox(width: 8),
          Expanded(child: Text(requests.length == 1 ? '1 swap request' : '${requests.length} swap requests', style: Figma.heading(19))),
        ]),
        const SizedBox(height: 4),
        Text('Pick who it goes to. The others are told no thanks.', style: Figma.body(13)),
        for (final q in requests) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FutureBuilder<PublicProfile?>(
                future: _profiles[q.from] ??= widget.profiles.get(q.from),
                builder: (context, snap) => InkWell(
                  onTap: () => _openRequester(q.from),
                  child: Row(children: [
                    PersonAvatar(profile: snap.data, size: 28),
                    const SizedBox(width: 8),
                    Expanded(child: Text(snap.data?.name ?? PublicProfile.anonymous, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700))),
                    Text('Profile', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w700)),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: Figma.forest),
                  ]),
                ),
              ),
              const SizedBox(height: 6),
              Text(q.offerTitle != null ? 'Offers in return: ${q.offerTitle}' : 'Not offering anything back', style: Figma.body(14, color: Figma.ink)),
              if (q.note != null) Text('“${q.note}”', style: Figma.body(14, color: Figma.inkSoft)),
              Text('Hand over at ${q.hub}', style: Figma.body(13)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                FilledButton(
                  onPressed: () => _accept(q),
                  style: FilledButton.styleFrom(backgroundColor: Figma.forest),
                  child: Text('Say yes', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
                ),
                TextButton(
                  onPressed: () => _decline(q),
                  child: Text('No thanks', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600)),
                ),
                TextButton(
                  onPressed: () => _messageRequester(q.from),
                  child: Text('Message', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w600)),
                ),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  final Map<String, Future<PublicProfile?>> _profiles = {};

  void _messageRequester(String uid) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatScreen(me: r.userId, other: uid, itemId: r.id, itemTitle: r.itemType, chats: widget.chats)),
      );

  void _openRequester(String uid) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PublicProfileScreen(uid: uid, profiles: widget.profiles, onMessage: () => _messageRequester(uid))),
      );

  Future<void> _accept(SwapRequest q) async {
    final code = await widget.claims.acceptRequest(r.id, q);
    if (!mounted) return;
    if (code == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t accept. Someone may already have it.')));
      return;
    }
    // Everyone else is told no thanks.
    for (final other in r.pendingRequests.where((o) => o.from != q.from)) {
      widget.claims.declineRequest(r.id, other.from);
    }
    setState(() => _r = r.copyWith(
          claimedBy: q.from,
          claimHub: q.hub,
          claimExpiresAt: DateTime.now().add(const Duration(days: ClaimService.claimDays)),
          swapRequests: {
            for (final e in r.swapRequests.entries)
              e.key: e.key == q.from ? e.value.copyWith(status: SwapRequest.accepted) : e.value.copyWith(status: SwapRequest.declined),
          },
        ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Swap agreed! Leave it at ${q.hub}, labelled with code $code.')));
  }

  Future<void> _decline(SwapRequest q) async {
    final ok = await widget.claims.declineRequest(r.id, q.from);
    if (!mounted) return;
    if (ok) {
      setState(() => _r = r.copyWith(swapRequests: {...r.swapRequests, q.from: q.copyWith(status: SwapRequest.declined)}));
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Told them no thanks.' : 'Couldn’t save. Check your connection.')));
  }

  Widget _handoverCard() {
    final stage = ClaimService.stage(r)!;
    final hub = r.claimHub ?? 'a partner hub';
    final by = r.claimExpiresAt == null ? '' : ' by ${shortDate(r.claimExpiresAt!)}';
    final (title, body, tint) = switch (stage) {
      HandoverStage.waitingDropOff => ('Someone claimed this!', 'Leave it at $hub$by, labelled with this code. They give the same code to collect it.', Figma.goldSoft),
      HandoverStage.readyAtHub => ('Waiting for pick-up', 'You left it at $hub. They have until${by.isEmpty ? ' the claim ends' : by.replaceFirst(' by', '')} to collect it.', Figma.sky),
      HandoverStage.done => ('Handed over ✓', 'They collected it from $hub. It counts as done.', Figma.mint),
      HandoverStage.expired => ('Claim lapsed', 'It wasn’t collected within ${ClaimService.claimDays} days, so it’s open to swap again.', Figma.paper),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.surface(tint, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.handshake_outlined, color: Figma.ink, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700))),
        ]),
        const SizedBox(height: 6),
        Text(body, style: Figma.body(14, color: Figma.ink)),
        if (stage == HandoverStage.waitingDropOff) ...[
          const SizedBox(height: 10),
          FutureBuilder<String?>(
            future: _codeFuture ??= widget.claims.code(r.id),
            builder: (context, snap) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Text('Code  ${snap.data ?? '······'}', style: Figma.heading(20, weight: FontWeight.w700).copyWith(letterSpacing: 2)),
            ),
          ),
        ],
        if (stage == HandoverStage.waitingDropOff || stage == HandoverStage.readyAtHub) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (stage == HandoverStage.waitingDropOff)
              FilledButton(
                onPressed: _droppedOff,
                style: FilledButton.styleFrom(backgroundColor: Figma.forest),
                child: Text('I’ve dropped it off', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
              ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(me: r.userId, other: r.claimedBy!, itemId: r.id, itemTitle: r.itemType, chats: widget.chats),
                ),
              ),
              child: Text('Message them', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PublicProfileScreen(
                    uid: r.claimedBy!,
                    onMessage: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(me: r.userId, other: r.claimedBy!, itemId: r.id, itemTitle: r.itemType, chats: widget.chats),
                      ),
                    ),
                  ),
                ),
              ),
              child: Text('Their profile', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: _releaseClaim,
              child: Text('End claim', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600)),
            ),
          ]),
        ],
      ]),
    );
  }

  Future<String?>? _codeFuture;

  Future<void> _changeOption() async {
    if (ItemFlow.changeLockedReason(r) != null) return;
    final choice = await showModalBottomSheet<OptionChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => ChangeOptionSheet(record: r),
    );
    if (choice == null || !mounted) return;
    final before = r;
    final ok = await widget.update(r.id, ItemChange.update(before, choice));
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t save. Check your connection.')));
      return;
    }
    final after = ItemChange.apply(before, choice);
    setState(() {
      _r = after;
      _completed = after.isCompleted;
      _listed = after.listed;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Changed to ${optionLabel(after)}')));
  }

  /// Edits made on this screen, shown before the list reloads.
  late String? _name = widget.record.name;
  late String? _itemType = widget.record.itemType;
  late String? _size = widget.record.size;
  late String? _colour = widget.record.colour;

  Future<void> _edit() async {
    final edit = await showModalBottomSheet<ItemEdit>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _EditSheet(ItemEdit(name: _name, itemType: _itemType, size: _size, colour: _colour), lockDetails: !ItemFlow.canEditDetails(r)),
    );
    if (edit == null || !mounted) return;
    final ok = await SortService.updateSortData(r.id, edit.toMap());
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t save. Check your connection.')));
      return;
    }
    setState(() {
      _name = edit.name;
      _itemType = edit.itemType;
      _size = edit.size;
      _colour = edit.colour;
    });
  }

  Future<void> _toggleListed(bool value) async {
    if (!ItemFlow.canList(r)) return;
    setState(() {
      _listed = value;
      _saving = true;
    });
    final ok = await SortService.setListed(r.id, value);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (!ok) _listed = !value;
    });
    if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t update. Check your connection.')));
  }

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Condition', '${DecisionService.conditionLabel(r.conditionScore)} (${r.conditionScore}/5)'),
      (
        'Status',
        _completed
            ? 'Done ✓'
            : r.isKept
                ? (r.keepsake ? 'Keepsake' : 'Kept & wearing it')
                : r.isLater
                    ? 'Decide later'
                    : r.isRejected || r.isToDo
                        ? 'To do'
                        : 'Not decided yet'
      ),
      if (r.isCompleted) ('Points', pointsLabel(r)) else if (_completed) ('Points', '0 pts · points only come from QR check-ins'),
      if (r.checkInLocation != null) ('Checked in', r.checkInLocation!),
      if (r.plannedDropoffAt != null && !_completed) ('Drop-off day', shortDate(r.plannedDropoffAt!)),
      if (r.chosenDecision != null && r.chosenDecision != r.recommendation) ('You chose', r.chosenDecision!),
      if (r.resaleHigh > 0) ('Est. resale', '\$${r.resaleLow}–\$${r.resaleHigh}'),
      if (_itemType != null) ('Type', _itemType!),
      if (_size != null) ('Size', _size!),
      if (_colour != null) ('Colour', _colour!),
      if (r.decideBy != null && r.isLater) ('Look again', shortDate(r.decideBy!)),
      if (r.brand != null) ('Brand', r.brand!),
      if (r.materials.isNotEmpty) ('Materials', r.materials.join(', ')),
      ('Damage', r.damageTypes.isEmpty ? 'None noted' : r.damageTypes.join(', ')),
      if (r.rejectReasons.isNotEmpty) ('Not quite right', r.rejectReasons.join('; ')),
      if (r.rejectInstead != null) ('Would rather', r.rejectInstead!),
      if (r.rejectNote != null) ('Note', r.rejectNote!),
      if (r.wishlistChoice == 'offer')
        orgLocation(r.handoverHub ?? '') != null
            ? ('Offered to', '${r.handoverHub}, take it to ${orgLocation(r.handoverHub!)!.address}')
            : ('Offered to', 'Local organizations, drop at ${r.handoverHub ?? 'a partner hub'}'),
      if (r.wishlistChoice == 'dropoff') ('Drop-off', 'Usual drop-off spot'),
      if (r.isClaimed) ('Claimed', 'Pick-up at ${r.claimHub ?? 'a partner hub'}'),
      ('Sorted', SortRecord.ago(r.createdAt)),
    ];
    final color = decisionColor(r.recommendation);
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          if (r.backUrl == null)
            AspectRatio(aspectRatio: 1, child: GarmentPhoto(url: r.frontUrl, radius: 24))
          else
            Row(children: [
              for (final (label, url) in [('Front', r.frontUrl), ('Back', r.backUrl)]) ...[
                if (label == 'Back') const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AspectRatio(aspectRatio: 0.8, child: GarmentPhoto(url: url, radius: 20)),
                    const SizedBox(height: 4),
                    Text(label, style: Figma.body(13, color: Figma.muted)),
                  ]),
                ),
              ],
            ]),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Semantics(header: true, child: Text(_name ?? _itemType ?? 'Item', style: Figma.heading(30, weight: FontWeight.w700)))),
            if (ItemFlow.canRename(r))
              TextButton.icon(
                onPressed: _edit,
                icon: const Icon(Icons.edit_outlined, size: 18, color: Figma.forest),
                label: Text('Rename', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w700)),
              ),
          ]),
          const SizedBox(height: 10),
          // The recommendation in its decision colour, like the result card.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color, Color.lerp(color, Figma.ink, 0.3)!]),
              borderRadius: BorderRadius.circular(18),
              boxShadow: Figma.lift,
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Sorty recommended', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
                  Text(r.recommendation, style: Figma.heading(28, color: Colors.white, weight: FontWeight.w700)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: Text('${r.conditionScore}/5', style: Figma.heading(20, color: Colors.white, weight: FontWeight.w700)),
              ),
            ]),
          ),
          if (ClaimService.stage(r) != null) ...[
            const SizedBox(height: 12),
            _handoverCard(),
          ] else if (r.onBoard && r.pendingRequests.isNotEmpty) ...[
            const SizedBox(height: 12),
            _requestsCard(),
          ],
          const SizedBox(height: 12),
          _optionCard(),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            decoration: softCardDecoration(radius: 18),
            child: Column(children: [
              for (final (i, (label, value)) in rows.indexed) ...[
                if (i > 0) const Divider(height: 1, color: Figma.outline),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 110, child: Text(label, style: Figma.body(14, color: Figma.muted))),
                    Expanded(child: Text(value, style: Figma.body(15, color: Figma.ink))),
                  ]),
                ),
              ],
            ]),
          ),
          if (r.isToDo || _completed) ...[
            const SizedBox(height: 12),
            _impactCard(),
          ],
          // Up for grabs only for a planned item: not once it's done, kept,
          // undecided or claimed.
          if (ItemFlow.canList(r)) ...[
            const SizedBox(height: 12),
            Container(
              decoration: softCardDecoration(radius: 16),
              // Its own Material, so the tap ripple shows above the card colour.
              child: Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  value: _listed,
                  onChanged: _saving ? null : _toggleListed,
                  activeThumbColor: Figma.forest,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Text('Open to swap', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
                  subtitle: Text('Show this item in Community so others can claim it.', style: Figma.body(13)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: _deleting ? null : _delete,
              icon: _deleting
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Figma.goldText))
                  : const Icon(Icons.delete_outline, color: Figma.goldText),
              label: Text('Delete this item', style: Figma.body(15, color: Figma.goldText, weight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  /// What the owner plans to do, with a way to change it.
  Widget _optionCard() {
    final shown = r;
    final locked = ItemChange.lockedReason(shown);
    final current = ItemChange.current(shown);
    final color = current == null || current.option == ItemChange.later ? Figma.inkSoft : decisionColor(current.option);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: softCardDecoration(radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconBadge(current == null ? Icons.help_outline_rounded : Icons.flag_outlined, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('What you’ll do', style: Figma.body(13, color: Figma.muted)),
              Text(optionLabel(shown), style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700)),
            ]),
          ),
          if (locked == null)
            TextButton(
              onPressed: _changeOption,
              style: TextButton.styleFrom(
                backgroundColor: Figma.limeSoft,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: Figma.pill,
              ),
              child: Text(ItemFlow.onlyUndo(shown) ? 'Not done yet?' : 'Change', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w700)),
            )
          else
            const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.lock_outline_rounded, size: 20, color: Figma.muted)),
        ]),
        if (locked != null) ...[
          const SizedBox(height: 8),
          Text(locked, style: Figma.body(13)),
        ],
      ]),
    );
  }

  /// "I sold it" and the like. Impact itself lives in Settings > Your impact.
  Widget _impactCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.surface(Figma.mint, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_completed ? 'Done ✓' : 'Done with it? Let us know.', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
        if (!_completed && ItemFlow.canMarkDone(r)) ...[
          const SizedBox(height: 10),
          FilledButton(
            onPressed: _complete,
            style: primaryButton(),
            child: Text(
              ImpactService.doneLabel(r.finalDecision, offered: r.wishlistChoice == 'offer'),
              style: Figma.body(15, color: Colors.white, weight: FontWeight.w600),
            ),
          ),
        ],
      ]),
    );
  }
}

/// The details an owner can change later. They don't change the advice.
class ItemEdit {
  const ItemEdit({this.name, this.itemType, this.size, this.colour});
  final String? name;
  final String? itemType;
  final String? size;
  final String? colour;

  Map<String, dynamic> toMap() => {'name': name, 'itemType': itemType, 'size': size, 'colour': colour};
}

class _EditSheet extends StatefulWidget {
  const _EditSheet(this.initial, {this.lockDetails = false});
  final ItemEdit initial;
  /// Only the name can change: the item is done or claimed (see ItemFlow).
  final bool lockDetails;
  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final _name = TextEditingController(text: widget.initial.name);
  late String? _itemType = widget.initial.itemType;
  late String? _size = widget.initial.size;
  late String? _colour = widget.initial.colour;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Widget _pick(String label, List<String> choices, String? value, ValueChanged<String?> onChanged) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: DropdownButtonFormField<String>(
          initialValue: choices.contains(value) ? value : null,
          isExpanded: true,
          decoration: softInput(label),
          hint: Text(label, style: Figma.body(15, color: Figma.muted)),
          items: [for (final c in choices) DropdownMenuItem(value: c, child: Text(c, style: Figma.body(15, color: Figma.ink)))],
          onChanged: onChanged,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Rename or edit', style: Figma.heading(24)),
            const SizedBox(height: 12),
            TextField(controller: _name, autofocus: true, maxLength: 40, decoration: softInput('Name it whatever you like, e.g. “Old faithful”')),
            if (widget.lockDetails)
              Text('Type, size and colour can’t change once an item is done or claimed: they set its impact and what the other person expects.',
                  style: Figma.body(13, color: Figma.inkSoft))
            else ...[
              _pick('Type', itemTypes, _itemType, (v) => _itemType = v),
              _pick('Size', sizeChoices, _size, (v) => _size = v),
              _pick('Colour', colourChoices, _colour, (v) => _colour = v),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final name = _name.text.trim();
                Navigator.pop(context, ItemEdit(name: name.isEmpty ? null : name, itemType: _itemType, size: _size, colour: _colour));
              },
              style: primaryButton(),
              child: Text('Save', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// "Change what you'll do": pick another option for an item after deciding.
/// Returns the new choice, or nothing if closed.
class ChangeOptionSheet extends StatefulWidget {
  const ChangeOptionSheet({super.key, required this.record});
  final SortRecord record;
  @override
  State<ChangeOptionSheet> createState() => _ChangeOptionSheetState();
}

class _ChangeOptionSheetState extends State<ChangeOptionSheet> {
  late final OptionChoice? _current = ItemChange.current(widget.record);
  // Nothing picked yet on a finished item, so Save can't move it by accident.
  late String? _option = widget.record.isCompleted ? null : _current?.option;
  late bool _keepsake = _current?.keepsake ?? false;

  static const _icons = {
    ItemChange.notDoneYet: Icons.undo_rounded,
    'Resell': Icons.sell_outlined,
    'Donate': Icons.volunteer_activism_outlined,
    'Recycle': Icons.recycling,
    'Repair': Icons.build_outlined,
    'Keep': Icons.favorite_outline,
    ItemChange.later: Icons.schedule_rounded,
  };

  String _sub(String option) {
    final r = widget.record;
    if (option == ItemChange.notDoneYet) return 'Back to To do as ${r.finalDecision}';
    if (option == ItemChange.later) return 'Look again in 30 days';
    if (option == 'Keep') return 'Stays with you, no drop-off';
    if (option == r.recommendation) return 'What Sorty recommended';
    return 'Goes in your bag to do';
  }

  OptionChoice? get _picked => _option == null ? null : OptionChoice(_option!, keepsake: _option == 'Keep' && _keepsake);

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final picked = _picked;
    // Any pick on a finished item is a change: it goes back to To do.
    final changed = picked != null && (r.isCompleted || picked != _current);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Figma.outline, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 16),
          Text(ItemFlow.onlyUndo(r) ? 'Not done yet?' : 'Change what you’ll do', style: Figma.heading(24)),
          const SizedBox(height: 4),
          Text(
            ItemFlow.onlyUndo(r)
                ? 'This is marked done, so it can’t become something else. If it hasn’t really left yet, move it back to To do.'
                : 'Sorty recommended ${r.recommendation}. You can pick anything.',
            style: Figma.body(14),
          ),
          const SizedBox(height: 12),
          for (final option in ItemChange.choicesFor(r)) ...[
            _tile(option),
            if (option == 'Keep' && _option == 'Keep')
              Padding(
                padding: const EdgeInsets.fromLTRB(52, 0, 0, 8),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (label, value) in [('I’ll keep wearing it', false), ('It’s a keepsake', true)])
                    ChoiceChip(
                      label: Text(label),
                      selected: _keepsake == value,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _keepsake = value),
                      labelStyle: Figma.body(14, color: Figma.ink, weight: FontWeight.w600),
                      selectedColor: Figma.lime,
                      backgroundColor: Colors.white,
                      side: Figma.chipSide(_keepsake == value),
                    ),
                ]),
              ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: changed ? () => Navigator.pop(context, picked) : null,
            style: primaryButton(),
            child: Text('Save change', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }

  Widget _tile(String option) {
    final selected = _option == option;
    final color = option == ItemChange.later || option == ItemChange.notDoneYet ? Figma.inkSoft : decisionColor(option);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? Figma.limeSoft : Figma.field,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _option = option),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                IconBadge(_icons[option] ?? Icons.circle_outlined, color: color, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(option, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
                    Text(_sub(option), style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
                Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? Figma.forest : Figma.muted),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
