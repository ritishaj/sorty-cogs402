import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/theme/app_colors.dart';

class OnlineResellersScreen extends StatefulWidget {
  const OnlineResellersScreen({super.key});

  @override
  State<OnlineResellersScreen> createState() => _OnlineResellersScreenState();
}

class _OnlineResellersScreenState extends State<OnlineResellersScreen> {
  static const List<_ResellerPlatform> _platforms = [
    _ResellerPlatform(
      name: 'Poshmark',
      description:
          'Social marketplace for new and secondhand fashion. List items in minutes and ship with a prepaid label.',
      bestFor: 'Best for: branded casual wear',
      url: 'https://poshmark.com',
      icon: Icons.storefront,
      color: Color(0xFFCF0032),
      cardColor: AppColors.cardPink,
    ),
    _ResellerPlatform(
      name: 'Depop',
      description:
          'Community-powered fashion marketplace popular with Gen Z. Great for unique and vintage finds.',
      bestFor: 'Best for: trendy & vintage',
      url: 'https://depop.com',
      icon: Icons.local_fire_department,
      color: Color(0xFFFF2300),
      cardColor: AppColors.cardOrange,
    ),
    _ResellerPlatform(
      name: 'ThredUp',
      description:
          'Online consignment and thrift store. Send a bag of clothes and they handle pricing and selling.',
      bestFor: 'Best for: everyday basics',
      url: 'https://thredup.com',
      icon: Icons.shopping_bag_outlined,
      color: Color(0xFF00A650),
      cardColor: AppColors.cardGreen,
    ),
    _ResellerPlatform(
      name: 'Vestiaire Collective',
      description:
          'Curated marketplace for pre-owned luxury fashion with authentication on every order.',
      bestFor: 'Best for: luxury & designer',
      url: 'https://vestiairecollective.com',
      icon: Icons.diamond_outlined,
      color: Color(0xFF1A1A2E),
      cardColor: AppColors.cardPurple,
    ),
    _ResellerPlatform(
      name: 'Facebook Marketplace',
      description:
          'Sell directly to local buyers with no shipping hassle. Perfect for quick, in-person transactions.',
      bestFor: 'Best for: local pickup',
      url: 'https://facebook.com/marketplace',
      icon: Icons.people_outline,
      color: Color(0xFF1877F2),
      cardColor: AppColors.cardBlue,
    ),
    _ResellerPlatform(
      name: 'Etsy',
      description:
          'Global marketplace known for handmade, vintage, and one-of-a-kind items with a creative community.',
      bestFor: 'Best for: handmade & vintage',
      url: 'https://etsy.com',
      icon: Icons.palette_outlined,
      color: Color(0xFFF56400),
      cardColor: AppColors.cardOrange,
    ),
    _ResellerPlatform(
      name: 'eBay',
      description:
          'The original online marketplace. Auction or fixed-price listings with global buyer reach.',
      bestFor: 'Best for: any category',
      url: 'https://ebay.com',
      icon: Icons.gavel,
      color: Color(0xFFE53238),
      cardColor: AppColors.cardPink,
    ),
  ];

  static const List<_SellingTip> _tips = [
    _SellingTip(
      title: 'Take great photos',
      description:
          'Use natural lighting and a clean background. Show the front, back, label, and any details.',
      icon: Icons.photo_camera_outlined,
    ),
    _SellingTip(
      title: 'Write honest descriptions',
      description:
          'Include brand, size, material, condition, and measurements. Honesty builds trust and reduces returns.',
      icon: Icons.edit_note,
    ),
    _SellingTip(
      title: 'Price competitively',
      description:
          'Research similar items on the platform. Start slightly higher so you have room to negotiate.',
      icon: Icons.attach_money,
    ),
    _SellingTip(
      title: 'Ship quickly',
      description:
          'Fast shipping earns positive reviews and repeat buyers. Have packaging ready in advance.',
      icon: Icons.local_shipping_outlined,
    ),
  ];

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
              _buildHeader(),
              const SizedBox(height: 24),
              ..._platforms.map((platform) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildPlatformCard(platform),
                  )),
              const SizedBox(height: 12),
              _buildTipsSection(),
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
                'Sell Online',
                style: GoogleFonts.alegreyaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'List your clothes on popular resale platforms',
                style: GoogleFonts.alegreyaSans(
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
            color: AppColors.resell.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.sell_outlined,
              color: AppColors.resell, size: 26),
        ),
      ],
    );
  }

  Widget _buildPlatformCard(_ResellerPlatform platform) {
    return GestureDetector(
      onTap: () => _openUrl(platform.url),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: platform.cardColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(platform.icon, color: platform.color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        platform.name,
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: platform.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          platform.bestFor,
                          style: GoogleFonts.alegreyaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: platform.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    platform.description,
                    style: GoogleFonts.alegreyaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.open_in_new,
                  size: 16, color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.lightbulb_outline,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'Selling Tips',
                style: GoogleFonts.alegreyaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...List.generate(_tips.length, (index) {
            final tip = _tips[index];
            return Padding(
              padding: EdgeInsets.only(
                  bottom: index < _tips.length - 1 ? 14 : 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(tip.icon, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tip.title,
                          style: GoogleFonts.alegreyaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tip.description,
                          style: GoogleFonts.alegreyaSans(
                            fontSize: 12,
                            color:
                                Colors.white.withValues(alpha: 0.85),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ResellerPlatform {
  final String name;
  final String description;
  final String bestFor;
  final String url;
  final IconData icon;
  final Color color;
  final Color cardColor;

  const _ResellerPlatform({
    required this.name,
    required this.description,
    required this.bestFor,
    required this.url,
    required this.icon,
    required this.color,
    required this.cardColor,
  });
}

class _SellingTip {
  final String title;
  final String description;
  final IconData icon;

  const _SellingTip({
    required this.title,
    required this.description,
    required this.icon,
  });
}
