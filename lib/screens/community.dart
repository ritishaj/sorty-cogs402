import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/screens/contact_page.dart';
import 'package:sorty/theme/app_colors.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final List<_EventData> _events = const [
    _EventData(
      name: 'Clothing Swap Party',
      date: 'Jun 14, 2026',
      location: 'Community Hall, Main St',
      icon: Icons.swap_horiz,
      color: AppColors.cardPink,
      iconColor: AppColors.accent,
    ),
    _EventData(
      name: 'Repair Café',
      date: 'Jun 21, 2026',
      location: 'Green Space Hub',
      icon: Icons.build_outlined,
      color: AppColors.cardOrange,
      iconColor: AppColors.repair,
    ),
    _EventData(
      name: 'Sustainable Fashion Workshop',
      date: 'Jul 5, 2026',
      location: 'City Library, Room 4B',
      icon: Icons.design_services_outlined,
      color: AppColors.cardPurple,
      iconColor: AppColors.primary,
    ),
    _EventData(
      name: 'Community Clean-Up',
      date: 'Jul 12, 2026',
      location: 'Riverside Park',
      icon: Icons.eco_outlined,
      color: AppColors.cardGreen,
      iconColor: AppColors.resell,
    ),
  ];

  final List<_TipData> _tips = const [
    _TipData(
      author: 'Emma R.',
      text:
          'I turned my old jeans into a tote bag — super easy and it saves so much waste!',
      likes: 42,
      icon: Icons.volunteer_activism,
      color: AppColors.donate,
    ),
    _TipData(
      author: 'Carlos M.',
      text:
          'Cold water washing extends clothing life by years. My favourite shirts still look brand new.',
      likes: 38,
      icon: Icons.water_drop_outlined,
      color: AppColors.info,
    ),
    _TipData(
      author: 'Aisha K.',
      text:
          'Buying secondhand doesn\'t mean compromising on style — I found a vintage blazer for \$5!',
      likes: 55,
      icon: Icons.shopping_bag_outlined,
      color: AppColors.resell,
    ),
    _TipData(
      author: 'Liam T.',
      text:
          'Iron-on patches are a game changer for small holes. Adds character too!',
      likes: 29,
      icon: Icons.auto_fix_high,
      color: AppColors.repair,
    ),
  ];

  final List<_InitiativeData> _initiatives = const [
    _InitiativeData(
      title: 'Textile Recycling Program',
      description: 'Drop off worn-out textiles at 12 locations across the city.',
      icon: Icons.recycling,
      color: AppColors.recycle,
      cardColor: AppColors.cardOrange,
    ),
    _InitiativeData(
      title: 'Community Repair Workshops',
      description:
          'Free monthly sessions — learn to mend zippers, buttons & hems.',
      icon: Icons.handyman_outlined,
      color: AppColors.repair,
      cardColor: AppColors.cardPink,
    ),
    _InitiativeData(
      title: 'Clothing Donation Drives',
      description:
          'Quarterly drives partnered with local shelters and charities.',
      icon: Icons.card_giftcard,
      color: AppColors.donate,
      cardColor: AppColors.cardBlue,
    ),
  ];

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
              _buildUpcomingEvents(),
              const SizedBox(height: 28),
              _buildCommunityTips(),
              const SizedBox(height: 28),
              _buildLocalInitiatives(),
              const SizedBox(height: 28),
              _buildJoinBanner(),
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
              Text(
                'Community',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Connect, share & make an impact together',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.groups_outlined,
              color: AppColors.primary, size: 26),
        ),
      ],
    );
  }

  Widget _buildUpcomingEvents() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Upcoming Events',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              'See all',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final event = _events[index];
              return _buildEventCard(event);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventCard(_EventData event) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: event.color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: event.iconColor.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(event.icon, color: event.iconColor, size: 22),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Free',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: event.iconColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            event.name,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            children: [
              Icon(Icons.calendar_today,
                  size: 12, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  event.date,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on_outlined,
                  size: 12, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  event.location,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Community Tips',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Share',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(_tips.length, (index) {
          final tip = _tips[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index < _tips.length - 1 ? 12 : 0),
            child: _buildTipCard(tip),
          );
        }),
      ],
    );
  }

  Widget _buildTipCard(_TipData tip) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: tip.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(tip.icon, color: tip.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      tip.author,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.favorite,
                        size: 14,
                        color: AppColors.accent.withValues(alpha: 0.7)),
                    const SizedBox(width: 4),
                    Text(
                      '${tip.likes}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tip.text,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalInitiatives() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Local Initiatives',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(_initiatives.length, (index) {
          final initiative = _initiatives[index];
          return Padding(
            padding: EdgeInsets.only(
                bottom: index < _initiatives.length - 1 ? 12 : 0),
            child: _buildInitiativeCard(initiative),
          );
        }),
      ],
    );
  }

  Widget _buildInitiativeCard(_InitiativeData initiative) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: initiative.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: initiative.color.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(initiative.icon, color: initiative.color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  initiative.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  initiative.description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_forward_ios,
                size: 14, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinBanner() {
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
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child:
                const Icon(Icons.favorite_outline, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            'Join the Movement',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Together we can reduce textile waste and build a more sustainable future. '
            'Every small action counts!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatBadge('2.4k', 'Members'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatBadge('180+', 'Events'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatBadge('5 tons', 'Saved'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactPage()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Get Involved',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventData {
  final String name;
  final String date;
  final String location;
  final IconData icon;
  final Color color;
  final Color iconColor;

  const _EventData({
    required this.name,
    required this.date,
    required this.location,
    required this.icon,
    required this.color,
    required this.iconColor,
  });
}

class _TipData {
  final String author;
  final String text;
  final int likes;
  final IconData icon;
  final Color color;

  const _TipData({
    required this.author,
    required this.text,
    required this.likes,
    required this.icon,
    required this.color,
  });
}

class _InitiativeData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color cardColor;

  const _InitiativeData({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.cardColor,
  });
}
