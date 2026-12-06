import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/data/clear_out.dart' show shortDate;
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/my_sorts.dart' show GarmentPhoto;
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/everyday_impact.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Everything the participant has finished, newest first. Deleting an item
/// here takes it off their impact and takes away the points it earned.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.records, this.onDelete});

  /// Tests pass their own items; the app reads the signed-in user's.
  final Stream<List<SortRecord>>? records;

  /// Tests replace the delete call.
  final Future<bool> Function(SortRecord r)? onDelete;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final Stream<List<SortRecord>>? _stream = widget.records ??
      (FirebaseAuth.instance.currentUser == null ? null : SortService.userSortRecords(FirebaseAuth.instance.currentUser!.uid));

  /// Hidden right away while the delete is saved.
  final Set<String> _removed = {};

  Future<void> _delete(SortRecord r) async {
    final item = ImpactService.forItem(r.itemType, r.finalDecision);
    final points = RewardsService.itemPoints(r);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Delete from history?', style: Figma.heading(22)),
        content: Text(
          '“${r.title}” will be removed from your history and its photos deleted. '
          'Your impact goes down${ImpactService.keepsInUse(r.finalDecision) ? ' by the water for ${EverydayImpact.showersFor(item.waterLitres)}' : ''}'
          '${points > 0 ? ' and you lose the $points points it earned' : ''}.',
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
    setState(() => _removed.add(r.id));
    final ok = await (widget.onDelete ?? (r) => SortService.deleteSort(r, completed: true))(r);
    if (!mounted) return;
    if (!ok) setState(() => _removed.remove(r.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Deleted from your history.' : 'Couldn’t delete. Check your connection.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const header = PageHeader('Your history', subtitle: 'Everything you’ve finished', icon: Icons.history);
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: StreamBuilder<List<SortRecord>>(
        stream: _stream,
        builder: (context, snapshot) {
          Widget message(String text) => ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  header,
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: softCardDecoration(),
                    child: Text(text, style: Figma.body(16), textAlign: TextAlign.center),
                  ),
                ],
              );
          if (snapshot.hasError) return message('Couldn’t load your history.');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Figma.forest));
          final done = snapshot.data!
              .where((r) => ImpactService.countsTowardImpact(r) && !_removed.contains(r.id))
              .toList()
            ..sort((a, b) => (b.completedAt ?? DateTime(0)).compareTo(a.completedAt ?? DateTime(0)));
          if (done.isEmpty) {
            return message('Nothing finished yet. Items show up here once you drop them off, sell, repair or hand them over.');
          }
          final impact = ImpactService.completed(done);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              header,
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: Figma.surface(Figma.limeSoft, radius: 16),
                child: Text(
                  '${done.length} item${done.length == 1 ? '' : 's'} · water for ${EverydayImpact.showersFor(impact.waterLitres)}',
                  style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              for (final r in done) _row(r),
            ],
          );
        },
      ),
    );
  }

  Widget _row(SortRecord r) {
    final i = ImpactService.forItem(r.itemType, r.finalDecision);
    final picture = ImpactService.keepsInUse(r.finalDecision) ? '${EverydayImpact.showersFor(i.waterLitres)} of water' : 'kept out of landfill';
    final when = r.completedAt == null ? null : shortDate(r.completedAt!);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: softCardDecoration(),
      child: Row(children: [
        SizedBox(width: 56, height: 56, child: GarmentPhoto(url: r.frontUrl, radius: 10)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              [r.finalDecision, if (when != null) when, picture].join(' · '),
              style: Figma.body(13),
            ),
          ]),
        ),
        IconButton(
          tooltip: 'Delete ${r.title} from history',
          onPressed: () => _delete(r),
          icon: const Icon(Icons.delete_outline, color: Figma.inkSoft),
        ),
      ]),
    );
  }
}
