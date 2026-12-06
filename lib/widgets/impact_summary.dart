import 'package:flutter/material.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/everyday_impact.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// The impact card's contents, in everyday terms:
/// 1. what you did (pieces, hangers, money), 2. one picture you can imagine,
/// 3. progress to the next milestone, 4. the exact numbers one tap away,
/// 5. what everyone did together.
class ImpactSummary extends StatefulWidget {
  const ImpactSummary({super.key, required this.records, this.showCommunity = true});

  final List<SortRecord> records;
  final bool showCommunity;

  @override
  State<ImpactSummary> createState() => _ImpactSummaryState();
}

class _ImpactSummaryState extends State<ImpactSummary> {
  bool _open = false;
  late final Future<int?>? _community = widget.showCommunity ? CommunityImpact.itemsFinished() : null;

  @override
  Widget build(BuildContext context) {
    final e = EverydayImpact(widget.records);
    if (e.finished == 0) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(e.headline, style: Figma.body(15, color: Figma.ink)),
        const SizedBox(height: 10),
        _milestone(e),
        _together(),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // 1. Things, not kilograms.
      Wrap(spacing: 8, runSpacing: 8, children: [
        _chip(Icons.autorenew_rounded, EverydayImpact.plural(e.secondLives, 'piece'), 'got a second life'),
        _chip(Icons.checkroom_outlined, EverydayImpact.plural(e.hangers, 'hanger'), 'freed up'),
        if (e.resaleDollars > 0) _chip(Icons.sell_outlined, '\$${e.resaleDollars}', 'from reselling (est.)'),
      ]),
      const SizedBox(height: 12),
      // 2 + 3. One picture, in large type.
      Text(e.headline, style: Figma.heading(20, weight: FontWeight.w700)),
      const SizedBox(height: 12),
      // 4. A bar to the next milestone.
      _milestone(e),
      const SizedBox(height: 6),
      // The exact figures, one tap away.
      TextButton.icon(
        onPressed: () => setState(() => _open = !_open),
        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 40), alignment: Alignment.centerLeft),
        icon: Icon(_open ? Icons.expand_less : Icons.expand_more, color: Figma.forest),
        label: Text(_open ? 'Hide the numbers' : 'Show the numbers', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w700)),
      ),
      if (_open) ...[
        for (final d in e.details)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 6), child: Icon(Icons.circle, size: 6, color: Figma.forest)),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: d.picture, style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600)),
                  TextSpan(text: '  ·  ${d.exact}', style: Figma.body(13, color: Figma.inkSoft)),
                ])),
              ),
            ]),
          ),
        Text('Estimates, assuming each item gets used again.', style: Figma.body(12, color: Figma.inkSoft)),
      ],
      // 5. Together.
      _together(),
    ]);
  }

  Widget _chip(IconData icon, String value, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: softShadow),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: Figma.leafText),
          const SizedBox(width: 6),
          Text(value, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w800)),
          const SizedBox(width: 4),
          Text(label, style: Figma.body(13, color: Figma.ink)),
        ]),
      );

  Widget _milestone(EverydayImpact e) => Semantics(
        label: '${e.finished} of ${e.nextMilestone} items. ${e.milestoneText}',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: e.progress,
              minHeight: 10,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation(Figma.forest),
            ),
          ),
          const SizedBox(height: 4),
          Text('${e.finished} done · ${e.milestoneText}', style: Figma.body(13, color: Figma.ink, weight: FontWeight.w600)),
        ]),
      );

  Widget _together() {
    if (_community == null) return const SizedBox.shrink();
    return FutureBuilder<int?>(
      future: _community,
      builder: (context, snap) {
        final n = snap.data;
        if (n == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(children: [
            const Icon(Icons.groups_outlined, size: 18, color: Figma.leafText),
            const SizedBox(width: 6),
            Expanded(
              child: Text('Together, Sorty users have finished ${EverydayImpact.plural(n, 'piece')} so far.',
                  style: Figma.body(13, color: Figma.ink)),
            ),
          ]),
        );
      },
    );
  }
}
