import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/theme/app_colors.dart';

class SortHistoryScreen extends StatefulWidget {
  const SortHistoryScreen({super.key});

  @override
  State<SortHistoryScreen> createState() => _SortHistoryScreenState();
}

class _SortHistoryScreenState extends State<SortHistoryScreen> {
  List<Map<String, dynamic>> _sorts = [];
  bool _isLoading = true;
  String? _filterDecision;

  @override
  void initState() {
    super.initState();
    _loadSorts();
  }

  Future<void> _loadSorts() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('sorts')
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _sorts = snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredSorts {
    if (_filterDecision == null) return _sorts;
    return _sorts
        .where((s) => s['decision'] == _filterDecision)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Sort History',
          style: GoogleFonts.alegreyaSans(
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
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _filteredSorts.isEmpty
                    ? _buildEmptyState()
                    : _buildSortList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [null, 'Resell', 'Donate', 'Recycle', 'Repair'];
    final labels = ['All', 'Resell', 'Donate', 'Recycle', 'Repair'];
    final colors = [
      AppColors.primary,
      AppColors.resell,
      AppColors.donate,
      AppColors.recycle,
      AppColors.repair,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: List.generate(filters.length, (index) {
            final isSelected = _filterDecision == filters[index];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(labels[index]),
                labelStyle: GoogleFonts.alegreyaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
                selected: isSelected,
                selectedColor: colors[index],
                backgroundColor: AppColors.surfaceVariant,
                showCheckmark: false,
                side: Figma.chipSide(isSelected),
                shape: const StadiumBorder(),
                onSelected: (_) {
                  setState(() => _filterDecision = filters[index]);
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checkroom_outlined, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            _filterDecision == null
                ? 'No sorts yet'
                : 'No ${_filterDecision!.toLowerCase()} items',
            style: GoogleFonts.alegreyaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start sorting your clothes to see history here',
            style: GoogleFonts.alegreyaSans(
              fontSize: 14,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortList() {
    return RefreshIndicator(
      onRefresh: _loadSorts,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredSorts.length,
        itemBuilder: (context, index) {
          return _buildSortCard(_filteredSorts[index]);
        },
      ),
    );
  }

  Widget _buildSortCard(Map<String, dynamic> sort) {
    final decision = sort['decision'] as String? ?? 'Unknown';
    final score = sort['conditionScore'] as int? ?? 0;
    final imageUrls = sort['imageUrls'] as Map<String, dynamic>? ?? {};
    final frontUrl = imageUrls['front'] as String?;
    final createdAt = sort['createdAt'] as Timestamp?;
    final date = createdAt?.toDate();

    Color decisionColor;
    IconData decisionIcon;
    switch (decision) {
      case 'Resell':
        decisionColor = AppColors.resell;
        decisionIcon = Icons.sell_outlined;
        break;
      case 'Donate':
        decisionColor = AppColors.donate;
        decisionIcon = Icons.volunteer_activism_outlined;
        break;
      case 'Recycle':
        decisionColor = AppColors.recycle;
        decisionIcon = Icons.recycling;
        break;
      case 'Repair':
        decisionColor = AppColors.repair;
        decisionIcon = Icons.build_outlined;
        break;
      default:
        decisionColor = AppColors.textTertiary;
        decisionIcon = Icons.help_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: frontUrl != null
                  ? CachedNetworkImage(
                      imageUrl: frontUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.checkroom,
                            color: AppColors.textTertiary),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.checkroom,
                            color: AppColors.textTertiary),
                      ),
                    )
                  : Container(
                      width: 72,
                      height: 72,
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.checkroom,
                          color: AppColors.textTertiary),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: decisionColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(decisionIcon,
                                size: 14, color: decisionColor),
                            const SizedBox(width: 4),
                            Text(
                              decision,
                              style: GoogleFonts.alegreyaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: decisionColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (score > 0) ...[
                        ...List.generate(5, (i) {
                          return Icon(
                            i < score ? Icons.star : Icons.star_border,
                            size: 16,
                            color: i < score
                                ? AppColors.warning
                                : AppColors.textTertiary,
                          );
                        }),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _getConditionLabel(score),
                    style: GoogleFonts.alegreyaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (date != null)
                    Text(
                      _formatDate(date),
                      style: GoogleFonts.alegreyaSans(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getConditionLabel(int score) {
    switch (score) {
      case 5:
        return 'Excellent Condition';
      case 4:
        return 'Very Good Condition';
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
