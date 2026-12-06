import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/everyday_impact.dart';
import 'package:sorty/widgets/impact_summary.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/my_sorts.dart' show decisionColor;
import 'package:sorty/widgets/soft_ui.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isLoading = true;
  int _totalSorts = 0;
  List<SortRecord> _done = const [];
  int _resellCount = 0;
  int _donateCount = 0;
  int _recycleCount = 0;
  int _repairCount = 0;
  ImpactEstimate _impact = const ImpactEstimate(kgDiverted: 0, co2Kg: 0, waterLitres: 0);
  int _hangers = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final snapshot = await FirebaseFirestore.instance.collection('sorts').where('userId', isEqualTo: user.uid).get();

      // Only items the user has dropped off / sold / repaired count (same rule as Profile).
      final done = snapshot.docs.map(SortRecord.fromDoc).where(ImpactService.countsTowardImpact).toList();
      _done = done;

      int resell = 0, donate = 0, recycle = 0, repair = 0;
      for (final r in done) {
        final decision = r.finalDecision;
        switch (decision) {
          case 'Resell':
            resell++;
            break;
          case 'Donate':
            donate++;
            break;
          case 'Recycle':
            recycle++;
            break;
          case 'Repair':
            repair++;
            break;
        }
      }

      if (mounted) {
        setState(() {
          _totalSorts = done.length;
          _impact = ImpactService.completed(done);
          _hangers = ImpactService.hangersFreed(done);
          _resellCount = resell;
          _donateCount = donate;
          _recycleCount = recycle;
          _repairCount = repair;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Figma.forest))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                const PageHeader('Your impact', subtitle: 'What your finished items add up to', icon: Icons.eco_outlined),
                _totalCard(),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: Figma.surface(Figma.mint, radius: 18),
                  child: ImpactSummary(records: _done),
                ),
                _section('In everyday terms'),
                _row(Icons.checkroom_outlined, '$_hangers hanger${_hangers == 1 ? '' : 's'}', 'freed up in your closet', Figma.forest),
                _row(Icons.shower_outlined, EverydayImpact.showersFor(_impact.waterLitres),
                    'worth of water saved · ${ImpactEstimate.litres(_impact.waterLitres)} L', Figma.skyText),
                _row(Icons.directions_car_outlined, EverydayImpact.driveFor(_impact.co2Kg),
                    'of driving, in CO₂ · ${ImpactEstimate.kg(_impact.co2Kg)} kg CO₂e', Figma.goldText),
                _row(Icons.delete_outline, '${ImpactEstimate.kg(_impact.kgDiverted)} kg',
                    'kept out of landfill · ${EverydayImpact.weightFor(_impact.kgDiverted)}', Figma.leafText),
                const SizedBox(height: 4),
                Text(
                  'Estimates, assuming each item gets used again. Counts items you’ve marked as dropped off, sold, repaired or handed over. '
                  '${ImpactService.sourcesText} ${EverydayImpact.sourceNote}',
                  style: Figma.body(12, color: Figma.muted),
                ),
                const SizedBox(height: 8),
                _howCalculated(),
                _section('Breakdown'),
                _breakdownRow(Icons.sell_outlined, 'Resell', _resellCount),
                _breakdownRow(Icons.volunteer_activism_outlined, 'Donate', _donateCount),
                _breakdownRow(Icons.recycling, 'Recycle', _recycleCount),
                _breakdownRow(Icons.build_outlined, 'Repair', _repairCount),
                const SizedBox(height: 18),
                _whyItMatters(),
              ],
            ),
    );
  }

  Widget _totalCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: Figma.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: Figma.lift,
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$_totalSorts item${_totalSorts == 1 ? '' : 's'} done', style: Figma.heading(32, color: Colors.white, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              _totalSorts == 0 ? 'Drop off, sell or repair something to start counting.' : 'Great job keeping clothes in use and out of landfill!',
              style: Figma.body(15, color: Colors.white, weight: FontWeight.w500),
            ),
          ]),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.emoji_events_outlined, color: Colors.white, size: 30),
        ),
      ]),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 24, 0, 12),
        child: Semantics(header: true, child: Text(title, style: Figma.heading(22, weight: FontWeight.w700))),
      );

  Widget _breakdownRow(IconData icon, String label, int count) {
    final share = _totalSorts > 0 ? count / _totalSorts : 0.0;
    final color = decisionColor(label);
    return _pill(Row(children: [
      IconBadge(icon, color: color),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(label, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
            const Spacer(),
            Text('$count · ${(share * 100).round()}%', style: Figma.body(14, color: Figma.ink)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: share, minHeight: 8, color: color, backgroundColor: color.withValues(alpha: 0.12)),
          ),
        ]),
      ),
    ]));
  }

  Widget _row(IconData icon, String value, String description, Color color) {
    return _pill(Row(children: [
      IconBadge(icon, color: color),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(description, style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    ]));
  }

  Widget _pill(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: softCardDecoration(radius: 16),
        child: child,
      );

  Widget _howCalculated() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: Figma.surface(Figma.limeSoft, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.calculate_outlined, color: Figma.forest, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text('How we calculate this', style: Figma.heading(20))),
        ]),
        const SizedBox(height: 8),
        Text(ImpactService.howCalculated, style: Figma.body(14, color: Figma.ink)),
        const SizedBox(height: 8),
        Text(ImpactService.assumptionText, style: Figma.body(14, color: Figma.ink)),
      ]),
    );
  }

  Widget _whyItMatters() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: Figma.surface(Figma.mint, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.eco_outlined, color: Figma.leafText, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text('Why it matters', style: Figma.heading(20))),
        ]),
        const SizedBox(height: 8),
        Text(
          'By sorting your clothes responsibly, you’re helping to close the loop on textile waste.',
          style: Figma.body(14, color: Figma.ink),
        ),
      ]),
    );
  }
}
