import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Figma.coralText;

class EventsListScreen extends StatelessWidget {
  const EventsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final events = [
      _Event('Clothing Swap Party', 'Jun 14, 2026', 'Community Hall, Main St', 'Bring 5+ clean items and swap with others!', Icons.swap_horiz, AppColors.accent, 'Free'),
      _Event('Repair Café', 'Jun 21, 2026', 'Green Space Hub', 'Volunteer tailors help fix your clothes for free.', Icons.build_outlined, dreamstillOrange, 'Free'),
      _Event('Sustainable Fashion Workshop', 'Jun 28, 2026', 'City Library, Room 4B', 'Learn about capsule wardrobes and slow fashion.', Icons.school_outlined, AppColors.primary, 'Free'),
      _Event('Community Clean-Up & Sort', 'Jul 5, 2026', 'Riverside Park', 'Collect and sort textile waste with neighbours.', Icons.park_outlined, AppColors.resell, 'Free'),
      _Event('Upcycling Masterclass', 'Jul 12, 2026', 'FabCycle Studio', 'Turn old clothes into new creations!', Icons.auto_awesome, AppColors.donate, '\$15'),
      _Event('Mending Circle', 'Jul 19, 2026', 'Britannia Community Centre', 'Bring items to mend together in a social setting.', Icons.favorite_outline, AppColors.accent, 'Free'),
      _Event('Vintage Pop-Up Market', 'Jul 26, 2026', 'Mount Pleasant', 'Shop and sell pre-loved vintage clothing.', Icons.storefront_outlined, AppColors.resell, 'Free entry'),
      _Event('Zero Waste Fashion Talk', 'Aug 2, 2026', 'SFU Harbour Centre', 'Panel discussion on fashion industry sustainability.', Icons.mic_outlined, AppColors.primary, 'Free'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
        title: Text('Upcoming Events', style: GoogleFonts.alegreyaSans(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppColors.divider)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final e = events[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(color: e.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                  child: Icon(e.icon, color: e.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(e.name, style: GoogleFonts.alegreyaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: e.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Text(e.price, style: GoogleFonts.alegreyaSans(fontSize: 11, fontWeight: FontWeight.w600, color: e.color)),
                        ),
                      ]),
                      const SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.calendar_today, size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(e.date, style: GoogleFonts.alegreyaSans(fontSize: 12, color: AppColors.textTertiary)),
                      ]),
                      const SizedBox(height: 2),
                      Row(children: [
                        Icon(Icons.location_on_outlined, size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Expanded(child: Text(e.location, style: GoogleFonts.alegreyaSans(fontSize: 12, color: AppColors.textTertiary))),
                      ]),
                      const SizedBox(height: 6),
                      Text(e.description, style: GoogleFonts.alegreyaSans(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Event {
  final String name, date, location, description, price;
  final IconData icon;
  final Color color;
  const _Event(this.name, this.date, this.location, this.description, this.icon, this.color, this.price);
}
