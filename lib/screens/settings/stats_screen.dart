import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/theme/app_colors.dart';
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

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Your Impact',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.divider),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTotalCard(),
                  const SizedBox(height: 20),
                  _buildBreakdownSection(),
                  const SizedBox(height: 24),
                  _buildImpactSection(),
                  const SizedBox(height: 24),
                  _buildEnvironmentalFacts(),
                ],
              ),
            ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '$_totalSorts',
            style: GoogleFonts.poppins(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            'Items Sorted',
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _totalSorts == 0
                ? 'Start sorting to track your impact!'
                : 'Great job keeping clothes out of landfills!',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Breakdown',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Resell',
                _resellCount,
                Icons.sell_outlined,
                AppColors.resell,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Donate',
                _donateCount,
                Icons.volunteer_activism_outlined,
                AppColors.donate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Recycle',
                _recycleCount,
                Icons.recycling,
                AppColors.recycle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Repair',
                _repairCount,
                Icons.build_outlined,
                AppColors.repair,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, int count, IconData icon, Color color) {
    final percentage =
        _totalSorts > 0 ? (count / _totalSorts * 100).round() : 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                '$percentage%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$count',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _totalSorts > 0 ? count / _totalSorts : 0,
              backgroundColor: AppColors.surfaceVariant,
              color: color,
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactSection() {
    final estimatedKg = ImpactEstimate.kg(_impact.kgDiverted);
    final estimatedWater = ImpactEstimate.litres(_impact.waterLitres);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Estimated Impact',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _buildImpactRow(
                Icons.delete_outline,
                '$estimatedKg kg',
                'textile waste diverted from landfill',
              ),
              const Divider(height: 24, color: AppColors.divider),
              _buildImpactRow(
                Icons.water_drop_outlined,
                '$estimatedWater L',
                'of water saved (approx., re-used items)',
              ),
              const Divider(height: 24, color: AppColors.divider),
              _buildImpactRow(
                Icons.co2,
                '${ImpactEstimate.kg(_impact.co2Kg)} kg',
                'CO₂e avoided (approx., re-used items)',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Counts items you’ve marked as dropped off, sold, repaired or handed over. ${ImpactService.sourcesText}',
          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildImpactRow(IconData icon, String value, String description) {
    return Row(
      children: [
        Icon(icon, color: AppColors.resell, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnvironmentalFacts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2D2D2D), Color(0xFF4A4A4A)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '💡 Why It Matters',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'The fashion industry produces approximately 10% of global carbon emissions — more than international flights and maritime shipping combined. By sorting your clothes responsibly, you\'re helping to close the loop on textile waste.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
