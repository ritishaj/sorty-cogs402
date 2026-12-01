import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

Color decisionColor(String decision) {
  switch (decision) {
    case 'Resell':
      return const Color(0xFF4C8059);
    case 'Donate':
      return const Color(0xFF4376BA);
    case 'Recycle':
      return const Color(0xFF946E18);
    case 'Repair':
      return const Color(0xFFB65B2C);
    case 'Keep':
      return const Color(0xFF7A5BA6);
    default:
      return Figma.inkSoft;
  }
}

/// "+50 pts · checked in with QR", for the item's detail page.
String pointsLabel(SortRecord r) =>
    RewardsService.isCheckedIn(r) ? '+${RewardsService.pointsCheckIn} pts · checked in with QR' : '0 pts · points only come from QR check-ins';

String statusLabel(SortRecord r) {
  if (r.isRejected) return 'Rejected';
  if (r.isCompleted) return r.completedVia == 'qr' ? 'Checked in ✓' : 'Done ✓';
  if (r.isKept) return 'Kept';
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
  const MySortsScreen({super.key});
  @override
  State<MySortsScreen> createState() => _MySortsScreenState();
}

class _MySortsScreenState extends State<MySortsScreen> {
  static const _filters = ['All', 'To do', 'Done', 'Rejected', 'Up for grabs'];
  String _filter = 'All';
  final Stream<List<SortRecord>>? _stream =
      FirebaseAuth.instance.currentUser == null ? null : SortService.userSortRecords(FirebaseAuth.instance.currentUser!.uid);

  static bool _inFilter(String filter, SortRecord r) => switch (filter) {
        'To do' => r.isToDo,
        'Done' => r.isCompleted || r.isKept,
        'Rejected' => r.isRejected,
        'Up for grabs' => r.listed,
        _ => true,
      };

  bool _matches(SortRecord r) => _inFilter(_filter, r);

  @override
  Widget build(BuildContext context) {
    const header = Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: PageHeader('My clothes', subtitle: 'Everything you’ve sorted, and where it’s at', icon: Icons.checkroom_outlined),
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
              return const Center(child: CircularProgressIndicator(color: Figma.lavenderDark));
            }
            final all = snapshot.data!.where((r) => !r.deleted).toList();
            if (all.isEmpty) return message('Nothing sorted yet. Scan your first item from the Sort tab.');
            final shown = all.where(_matches).toList();
            final bag = all.where((r) => r.inBag).length;
            return Column(children: [
              header,
              if (bag > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  child: Material(
                    color: Figma.cream,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClearOutBagScreen())),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.shopping_bag_outlined, color: Figma.orangeText, size: 24),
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
                        labelStyle: Figma.body(14, color: _filter == f ? Colors.white : Figma.ink, weight: FontWeight.w600),
                        selectedColor: Figma.lavenderDark,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: _filter == f ? Figma.lavenderDark : Figma.outline),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                child: shown.isEmpty
                    ? Center(child: Text('Nothing here yet.', style: Figma.body(15)))
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
            ]);
          },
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
                  if (r.listed)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _badge(r.isClaimed ? 'Claimed' : 'Up for grabs', Figma.lavender),
                    ),
                  if (RewardsService.isCheckedIn(r))
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _badge('+${RewardsService.itemPoints(r)} pts', Figma.cream),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child:
                    Text(r.itemType ?? 'Item', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Row(children: [
                Text(r.finalDecision, style: Figma.body(14, color: decisionColor(r.finalDecision), weight: FontWeight.w600)),
                const Spacer(),
                Text(statusLabel(r), style: Figma.body(12, color: Figma.muted)),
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
  const SortDetailScreen({super.key, required this.record});
  final SortRecord record;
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
                ? 'Its photos and details will be removed. You keep the points and impact, since you really did finish it.'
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
    setState(() => _completed = true);
    final ok = await SortService.recordOutcome(r.id, 'completed', {'completedVia': 'self-report'});
    if (!mounted) return;
    if (!ok) {
      setState(() => _completed = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t update. Check your connection.')));
    }
  }

  SortRecord get r => widget.record;

  Future<void> _toggleListed(bool value) async {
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
      ('Condition', '${DecisionService.conditionLabel(r.conditionScore)} (${r.conditionScore}/4)'),
      (
        'Status',
        _completed
            ? 'Done ✓'
            : r.isKept
                ? 'Kept & wearing it'
                : r.isRejected
                    ? 'Rejected'
                    : r.isToDo
                        ? 'To do'
                        : 'Not decided yet'
      ),
      if (r.isCompleted) ('Points', pointsLabel(r)) else if (_completed) ('Points', '0 pts · points only come from QR check-ins'),
      if (r.checkInLocation != null) ('Checked in', r.checkInLocation!),
      if (r.plannedDropoffAt != null && !_completed) ('Drop-off day', shortDate(r.plannedDropoffAt!)),
      if (r.chosenDecision != null && r.chosenDecision != r.recommendation) ('You chose', r.chosenDecision!),
      if (r.resaleHigh > 0) ('Est. resale', '\$${r.resaleLow}–\$${r.resaleHigh}'),
      if (r.brand != null) ('Brand', r.brand!),
      if (r.materials.isNotEmpty) ('Materials', r.materials.join(', ')),
      ('Damage', r.damageTypes.isEmpty ? 'None noted' : r.damageTypes.join(', ')),
      if (r.rejectReasons.isNotEmpty) ('Why rejected', r.rejectReasons.join('; ')),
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
          Semantics(header: true, child: Text(r.itemType ?? 'Item', style: Figma.heading(30, weight: FontWeight.w700))),
          const SizedBox(height: 10),
          // The recommendation in its decision colour, like the result card.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color, Color.lerp(color, Figma.ink, 0.3)!]),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 6))],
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
                child: Text('${r.conditionScore}/4', style: Figma.heading(20, color: Colors.white, weight: FontWeight.w700)),
              ),
            ]),
          ),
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
          if (!r.isRejected && !r.isClaimed) ...[
            const SizedBox(height: 12),
            Container(
              decoration: softCardDecoration(radius: 16),
              child: SwitchListTile(
                value: _listed,
                onChanged: _saving ? null : _toggleListed,
                activeThumbColor: Figma.lavenderDark,
                title: Text('Up for grabs', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
                subtitle: Text('Show this item in Community so others can claim it.', style: Figma.body(13)),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: _deleting ? null : _delete,
              icon: _deleting
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Figma.orangeText))
                  : const Icon(Icons.delete_outline, color: Figma.orangeText),
              label: Text('Delete this item', style: Figma.body(15, color: Figma.orangeText, weight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _impactCard() {
    final i = ImpactService.forItem(r.itemType, r.finalDecision);
    final kg = ImpactEstimate.kg(i.kgDiverted);
    final what = ImpactService.keepsInUse(r.finalDecision)
        ? 'about $kg kg kept in use, saving about ${ImpactEstimate.kg(i.co2Kg)} kg CO₂e and ${ImpactEstimate.litres(i.waterLitres)} L of water'
        : 'about $kg kg kept out of landfill';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.card(Figma.mint, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.eco_outlined, color: Figma.greenText, size: 22),
        const SizedBox(height: 6),
        Text(_completed ? 'Counted in your impact: $what.' : 'When it’s done, this adds $what.', style: Figma.body(15, color: Figma.ink)),
        const SizedBox(height: 4),
        Text(ImpactService.estimateNote(r.finalDecision), style: Figma.body(12, color: Figma.inkSoft)),
        if (!_completed) ...[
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
