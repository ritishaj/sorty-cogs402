import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/models/sort_record.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isLoading = true;
  int _totalSorts = 0;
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

      final snapshot = await FirebaseFirestore.instance
          .collection('sorts')
          .where('userId', isEqualTo: user.uid)
          .get();

      // Only items the user has dropped off / sold / repaired count (same rule as Profile).
      final done = snapshot.docs.map(SortRecord.fromDoc).where((r) => r.isCompleted).toList();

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Figma.ink),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Figma.lavenderDark))
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              children: [
                Text('Your impact', style: Figma.heading(30)),
                const SizedBox(height: 18),
                _totalCard(),
                _section('Estimated impact'),
                _row(Icons.delete_outline, '${ImpactEstimate.kg(_impact.kgDiverted)} kg', 'kept out of landfill'),
                _row(Icons.checkroom_outlined, '$_hangers hanger${_hangers == 1 ? '' : 's'}', 'freed up in your closet'),
                _row(Icons.water_drop_outlined, '${ImpactEstimate.litres(_impact.waterLitres)} L', 'of water saved (estimate, if reused)'),
                _row(Icons.co2, '${ImpactEstimate.kg(_impact.co2Kg)} kg', 'CO₂e avoided (estimate, if reused)'),
                const SizedBox(height: 4),
                Text(
                  'Counts items you’ve marked as dropped off, sold, repaired or handed over. ${ImpactService.sourcesText}',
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
      padding: const EdgeInsets.all(20),
      decoration: Figma.card(Figma.lavender, radius: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$_totalSorts item${_totalSorts == 1 ? '' : 's'} done', style: Figma.heading(32, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          _totalSorts == 0
              ? 'Drop off, sell or repair something to start counting.'
              : 'Great job keeping clothes in use and out of landfill!',
          style: Figma.body(15, color: Figma.ink),
        ),
      ]),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
        child: Text(title, style: Figma.heading(20)),
      );

  Widget _breakdownRow(IconData icon, String label, int count) {
    final share = _totalSorts > 0 ? count / _totalSorts : 0.0;
    return _pill(Row(children: [
      Icon(icon, size: 22, color: Figma.ink),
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
            child: LinearProgressIndicator(value: share, minHeight: 6, color: Figma.lavenderDark, backgroundColor: Colors.white),
          ),
        ]),
      ),
    ]));
  }

  Widget _row(IconData icon, String value, String description) {
    return _pill(Row(children: [
      Icon(icon, size: 22, color: Figma.ink),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
          Text(description, style: Figma.body(13)),
        ]),
      ),
    ]));
  }

  Widget _pill(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: Figma.card(Figma.cream, radius: 24),
        child: child,
      );

  Widget _howCalculated() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: Figma.card(Figma.cream, radius: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('How we calculate this', style: Figma.heading(20)),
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
      decoration: Figma.card(Figma.pink, radius: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Why it matters', style: Figma.heading(20)),
        const SizedBox(height: 8),
        Text(
          'By sorting your clothes responsibly, you’re helping to close the loop on textile waste.',
          style: Figma.body(14, color: Figma.ink),
        ),
      ]),
    );
  }
}
