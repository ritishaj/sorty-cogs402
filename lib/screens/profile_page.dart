import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/settings/settings_screen.dart';
import 'package:sorty/screens/challenges.dart';
import 'package:sorty/screens/avatar_setup.dart';
import 'package:sorty/screens/profile_setup.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

class ProfilePage extends StatefulWidget {
  final AppUser user;
  const ProfilePage({super.key, required this.user});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _totalSorts = 0;
  int _resellCount = 0;
  int _donateCount = 0;
  int _recycleCount = 0;
  int _repairCount = 0;
  bool _isLoading = true;
  int _rewardPoints = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) { setState(() => _isLoading = false); return; }
      final snapshot = await FirebaseFirestore.instance.collection('sorts').where('userId', isEqualTo: user.uid).get();
      int resell = 0, donate = 0, recycle = 0, repair = 0;
      for (final doc in snapshot.docs) {
        switch (doc.data()['decision'] as String?) {
          case 'Resell': resell++; break;
          case 'Donate': donate++; break;
          case 'Recycle': recycle++; break;
          case 'Repair': repair++; break;
        }
      }
      if (mounted) setState(() { _totalSorts = snapshot.docs.length; _resellCount = resell; _donateCount = donate; _recycleCount = recycle; _repairCount = repair; _rewardPoints = snapshot.docs.length * 50; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildImpactOverview(),
              const SizedBox(height: 20),
              _buildBreakdown(),
              const SizedBox(height: 20),
              _buildQuickLinks(),
              const SizedBox(height: 20),
              _buildSocialLinks(),
              const SizedBox(height: 20),
              _buildSettingsButton(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final hasProfile = widget.user.name != null && widget.user.name!.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF9D97FF)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 3)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: widget.user.profileImageUrl != null
                      ? CachedNetworkImage(imageUrl: widget.user.profileImageUrl!, fit: BoxFit.cover, placeholder: (_, __) => const Icon(Icons.person, color: Colors.white, size: 36), errorWidget: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 36))
                      : Container(color: Colors.white.withValues(alpha: 0.2), child: const Icon(Icons.person, color: Colors.white, size: 36)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hasProfile ? widget.user.name! : 'Guest User', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(widget.user.email, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
              ),
              if (!hasProfile)
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSetupScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Text('Set Up', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: dreamstillOrange)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildProfileStat('$_totalSorts', 'Items Sorted', Icons.checkroom),
              Container(width: 1, height: 32, color: Colors.white.withValues(alpha: 0.3)),
              _buildProfileStat('$_rewardPoints', 'Points', Icons.star_rounded),
              Container(width: 1, height: 32, color: Colors.white.withValues(alpha: 0.3)),
              _buildProfileStat('${(_totalSorts * 0.5).toStringAsFixed(0)}kg', 'Saved', Icons.eco),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String value, String label, IconData icon) {
    return Expanded(
      child: Column(children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 18),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
      ]),
    );
  }

  Widget _buildImpactOverview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.cardGreen, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.eco, color: AppColors.resell, size: 22),
            const SizedBox(width: 8),
            Text('Your Environmental Impact', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _buildImpactMetric('${(_totalSorts * 2700)}L', 'Water Saved', Icons.water_drop_outlined)),
            Expanded(child: _buildImpactMetric('${(_totalSorts * 3.6).toStringAsFixed(1)}kg', 'CO₂ Avoided', Icons.co2)),
          ]),
        ],
      ),
    );
  }

  Widget _buildImpactMetric(String value, String label, IconData icon) {
    return Row(children: [
      Icon(icon, color: AppColors.resell, size: 18),
      const SizedBox(width: 6),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
      ]),
    ]);
  }

  Widget _buildBreakdown() {
    return Row(children: [
      Expanded(child: _buildSmallStat('Resell', _resellCount, AppColors.resell, Icons.sell_outlined)),
      const SizedBox(width: 8),
      Expanded(child: _buildSmallStat('Donate', _donateCount, AppColors.donate, Icons.volunteer_activism_outlined)),
      const SizedBox(width: 8),
      Expanded(child: _buildSmallStat('Recycle', _recycleCount, AppColors.recycle, Icons.recycling)),
      const SizedBox(width: 8),
      Expanded(child: _buildSmallStat('Repair', _repairCount, const Color(0xFFD4762C), Icons.build_outlined)),
    ]);
  }

  Widget _buildSmallStat(String label, int count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text('$count', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
      ]),
    );
  }

  Widget _buildQuickLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Activities', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        _buildLinkCard(Icons.emoji_events_rounded, 'Challenges & Rewards', 'Complete tasks, earn coupons', dreamstillOrange,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChallengesScreen()))),
        const SizedBox(height: 8),
        _buildLinkCard(Icons.face_retouching_natural, 'My Avatar', 'Customize your character', AppColors.primary,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarSetupScreen()))),
      ],
    );
  }

  Widget _buildLinkCard(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
          ])),
          Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ]),
      ),
    );
  }

  Widget _buildSocialLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Follow Dreamstill', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSocialIcon(Icons.language, 'Website', 'https://www.dreamstill.ca'),
              _buildSocialIcon(Icons.photo_camera_outlined, 'Instagram', 'https://instagram.com/dreamstill'),
              _buildSocialIcon(Icons.smart_display_outlined, 'TikTok', 'https://tiktok.com/@dreamstill'),
              _buildSocialIcon(Icons.tag, 'LinkedIn', 'https://linkedin.com/company/dreamstill'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String label, String url) {
    return GestureDetector(
      onTap: () async { final uri = Uri.parse(url); if (await canLaunchUrl(uri)) await launchUrl(uri); },
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: dreamstillOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: dreamstillOrange, size: 22),
        ),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
      ]),
    );
  }

  Widget _buildSettingsButton() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.settings, color: AppColors.textSecondary, size: 22)),
          const SizedBox(width: 14),
          Text('Settings', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ]),
      ),
    );
  }
}
