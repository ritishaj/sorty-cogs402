import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/sort_history.dart';
import 'package:sorty/screens/events_list.dart';
import 'package:sorty/screens/challenges.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/models/app_user.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userData});
  final AppUser? userData;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppUser? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.userData != null) {
      _user = widget.userData;
      _isLoading = false;
    } else {
      _loadUserData();
    }
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userData != null && widget.userData != oldWidget.userData) {
      setState(() { _user = widget.userData; _isLoading = false; });
    }
  }

  Future<void> _loadUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final userData = await UserService.getAppUser(currentUser.uid);
        if (mounted) setState(() { _user = userData; _isLoading = false; });
      } catch (_) {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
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
              _buildHeader(),
              const SizedBox(height: 24),
              _buildHeroCard(),
              const SizedBox(height: 20),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildTipsSection(),
              const SizedBox(height: 24),
              _buildFunStats(),
              const SizedBox(height: 24),
              _buildImpactBanner(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_getGreeting(), style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(
                _isLoading ? 'Loading...' : _user?.name != null ? '${_user!.name}! 👋' : 'Welcome! 👋',
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        // Dreamstill leaf icon
        Container(
          width: 36, height: 36,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: dreamstillOrange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.eco, color: dreamstillOrange, size: 20),
        ),
        GestureDetector(
          onTap: () => MainNavigation.navigationKey.currentState?.updateIndex(4), // Profile tab
          child: Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: dreamstillOrange.withValues(alpha: 0.3), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _user?.profileImageUrl != null
                  ? CachedNetworkImage(imageUrl: _user!.profileImageUrl!, fit: BoxFit.cover,
                      placeholder: (_, __) => const Icon(Icons.person, color: AppColors.textTertiary),
                      errorWidget: (_, __, ___) => const Icon(Icons.person, color: AppColors.textTertiary))
                  : const Icon(Icons.person, color: AppColors.textTertiary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF6C63FF), Color(0xFF9D97FF), Color(0xFFB8B3FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          Positioned(right: -20, top: -20, child: Icon(Icons.checkroom, size: 120, color: Colors.white.withValues(alpha: 0.1))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.checkroom, color: Colors.white, size: 28),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                    child: Text('🌿 Sustainable', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Ready to sort\nyour clothes?', style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2)),
              const SizedBox(height: 8),
              Text('Snap a photo and we\'ll tell you what to do with your garment.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => MainNavigation.navigationKey.currentState?.updateIndex(2),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.checkroom, size: 20),
                      const SizedBox(width: 8),
                      Text('Start Sorting', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildActionCard(icon: Icons.map_outlined, title: 'Explore Map', subtitle: 'Find locations', color: AppColors.cardGreen, iconColor: AppColors.resell,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MapScreen())))),
            const SizedBox(width: 12),
            Expanded(child: _buildActionCard(icon: Icons.emoji_events_outlined, title: 'My Impact', subtitle: 'Stats & rewards', color: const Color(0xFFFFF0E0), iconColor: dreamstillOrange,
              onTap: () => MainNavigation.navigationKey.currentState?.updateIndex(4))),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildActionCard(icon: Icons.event_outlined, title: 'Events', subtitle: 'Swaps & cafés', color: AppColors.cardPink, iconColor: AppColors.accent,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EventsListScreen())))),
            const SizedBox(width: 12),
            Expanded(child: _buildActionCard(icon: Icons.history, title: 'History', subtitle: 'Past results', color: AppColors.cardBlue, iconColor: AppColors.donate,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SortHistoryScreen())))),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({required IconData icon, required String title, required String subtitle, required Color color, required Color iconColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 22)),
            const SizedBox(height: 12),
            Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsSection() {
    final tips = [
      _TipData('Wash cold', 'Save energy & prevent shrinkage', Icons.water_drop_outlined, AppColors.donate),
      _TipData('Air dry', 'Extends clothing lifespan 3x', Icons.air, AppColors.resell),
      _TipData('Repair first', 'Small fixes save big waste', Icons.build_outlined, dreamstillOrange),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sustainability Tips', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal, itemCount: tips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final tip = tips[index];
              return Container(
                width: 200, padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))]),
                child: Row(children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: tip.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(tip.icon, color: tip.color, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(tip.title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(tip.subtitle, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ])),
                ]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFunStats() {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.checkroom, color: dreamstillOrange, size: 22),
            const SizedBox(width: 8),
            Text('Sorty Community', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _buildStatBubble('1,247', 'Clothes Sorted', Icons.checkroom, AppColors.resell)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatBubble('892', 'Items Diverted', Icons.recycling, AppColors.donate)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatBubble('156', 'Users', Icons.people_outline, dreamstillOrange)),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatBubble(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildImpactBanner() {
    final facts = [
      '85% of textiles end up in landfills each year.',
      'The fashion industry produces 10% of global carbon emissions.',
      'It takes 2,700 litres of water to make one cotton t-shirt.',
      'The average garment is worn only 7 times before being discarded.',
      'Synthetic fabrics shed microplastics in every wash cycle.',
      '92 million tons of textile waste is created annually worldwide.',
      'Extending a garment\'s life by 9 months reduces its carbon footprint by 30%.',
      'Only 12% of clothing materials are recycled after use.',
    ];
    return StatefulBuilder(
      builder: (context, setLocalState) {
        final factIndex = DateTime.now().second % facts.length;
        return Container(
          width: double.infinity, padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('♻️ Did you know?', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 6),
              Text(facts[factIndex], style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70, height: 1.4)),
            ])),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => setLocalState(() {}),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.recycling, color: Colors.white, size: 28),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _TipData {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  const _TipData(this.title, this.subtitle, this.icon, this.color);
}
