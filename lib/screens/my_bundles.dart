import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/theme/app_colors.dart';

class MyBundlesScreen extends StatefulWidget {
  const MyBundlesScreen({super.key});

  @override
  State<MyBundlesScreen> createState() => _MyBundlesScreenState();
}

class _MyBundlesScreenState extends State<MyBundlesScreen> {
  List<Map<String, dynamic>> _sorts = [];
  bool _isLoading = true;

  static const List<_BundleCategory> _categories = [
    _BundleCategory(
      name: 'Resell',
      icon: Icons.sell_outlined,
      color: AppColors.resell,
      cardColor: AppColors.cardGreen,
      mapsQuery: 'consignment+shops+near+me',
    ),
    _BundleCategory(
      name: 'Donate',
      icon: Icons.volunteer_activism_outlined,
      color: AppColors.donate,
      cardColor: AppColors.cardBlue,
      mapsQuery: 'clothing+donation+drop+off+near+me',
    ),
    _BundleCategory(
      name: 'Recycle',
      icon: Icons.recycling,
      color: AppColors.recycle,
      cardColor: AppColors.cardOrange,
      mapsQuery: 'textile+recycling+near+me',
    ),
    _BundleCategory(
      name: 'Repair',
      icon: Icons.build_outlined,
      color: AppColors.repair,
      cardColor: AppColors.cardPink,
      mapsQuery: 'clothing+tailor+alterations+near+me',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadSorts();
  }

  Future<void> _loadSorts() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('sorts')
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _sorts =
            snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> _itemsForCategory(String category) {
    return _sorts.where((s) => s['decision'] == category).toList();
  }

  Future<void> _openDropOffLocations(String mapsQuery) async {
    final uri =
        Uri.parse('https://www.google.com/maps/search/$mapsQuery');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primary))
            : _sorts.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _loadSorts,
                    color: AppColors.primary,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 24),
                          ..._categories.map((cat) {
                            final items = _itemsForCategory(cat.name);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: _buildBundleCard(cat, items),
                            );
                          }),
                          const SizedBox(height: 20),
                        ],
                      ),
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
                'My Bundles',
                style: GoogleFonts.alegreyaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_sorts.length} item${_sorts.length == 1 ? '' : 's'} sorted',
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
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.inventory_2_outlined,
              color: AppColors.primary, size: 26),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _loadSorts,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.checkroom_outlined,
                      size: 64, color: AppColors.primary),
                ),
                const SizedBox(height: 24),
                Text(
                  'No bundles yet',
                  style: GoogleFonts.alegreyaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Sort your first garment to start building bundles!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.alegreyaSans(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBundleCard(
      _BundleCategory category, List<Map<String, dynamic>> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: category.cardColor,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: category.color.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(category.icon,
                      color: category.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${items.length} item${items.length == 1 ? '' : 's'}',
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${items.length}',
                    style: GoogleFonts.alegreyaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: category.color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No items in this bundle yet',
                style: GoogleFonts.alegreyaSans(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  Divider(color: AppColors.divider, height: 1),
              itemBuilder: (context, index) =>
                  _buildItemTile(items[index]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _openDropOffLocations(category.mapsQuery),
                icon: const Icon(Icons.location_on_outlined, size: 18),
                label: Text(
                  'View Drop-off Locations',
                  style: GoogleFonts.alegreyaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: category.color,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTile(Map<String, dynamic> sort) {
    final imageUrls = sort['imageUrls'] as Map<String, dynamic>? ?? {};
    final frontUrl = imageUrls['front'] as String?;
    final createdAt = sort['createdAt'] as Timestamp?;
    final date = createdAt?.toDate();
    final score = sort['conditionScore'] as int? ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: frontUrl != null
                ? CachedNetworkImage(
                    imageUrl: frontUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: 52,
                      height: 52,
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.checkroom,
                          color: AppColors.textTertiary, size: 20),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      width: 52,
                      height: 52,
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.checkroom,
                          color: AppColors.textTertiary, size: 20),
                    ),
                  )
                : Container(
                    width: 52,
                    height: 52,
                    color: AppColors.surfaceVariant,
                    child: const Icon(Icons.checkroom,
                        color: AppColors.textTertiary, size: 20),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (date != null)
                  Text(
                    _formatDate(date),
                    style: GoogleFonts.alegreyaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  _getConditionLabel(score),
                  style: GoogleFonts.alegreyaSans(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(4, (i) {
              return Icon(
                i < score ? Icons.star : Icons.star_border,
                size: 14,
                color: i < score
                    ? AppColors.warning
                    : AppColors.textTertiary,
              );
            }),
          ),
        ],
      ),
    );
  }

  String _getConditionLabel(int score) {
    switch (score) {
      case 4:
        return 'Excellent Condition';
      case 3:
        return 'Good Condition';
      case 2:
        return 'Fair Condition';
      case 1:
        return 'Poor Condition';
      default:
        return 'Pending Assessment';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _BundleCategory {
  final String name;
  final IconData icon;
  final Color color;
  final Color cardColor;
  final String mapsQuery;

  const _BundleCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.cardColor,
    required this.mapsQuery,
  });
}
