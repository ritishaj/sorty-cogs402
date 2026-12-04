import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/app_colors.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  static const Color _brandOrange = Figma.coralText;

  int _totalPoints = 1350;
  int _weeklyPoints = 280;
  int _streakDays = 7;

  final List<_ChallengeData> _activeChallenges = [
    const _ChallengeData(
      title: 'Sort 5 items this week',
      progress: 3,
      total: 5,
      points: 100,
      icon: Icons.checkroom,
      color: AppColors.primary,
      cardColor: AppColors.cardPurple,
    ),
    const _ChallengeData(
      title: 'Try all categories',
      progress: 2,
      total: 4,
      points: 150,
      icon: Icons.category_outlined,
      color: AppColors.donate,
      cardColor: AppColors.cardBlue,
    ),
    const _ChallengeData(
      title: 'Refer a friend',
      progress: 0,
      total: 1,
      points: 200,
      icon: Icons.person_add_outlined,
      color: AppColors.accent,
      cardColor: AppColors.cardPink,
    ),
    const _ChallengeData(
      title: 'Donate 3 items',
      progress: 1,
      total: 3,
      points: 120,
      icon: Icons.volunteer_activism,
      color: AppColors.resell,
      cardColor: AppColors.cardGreen,
    ),
  ];

  final List<_RewardData> _rewards = const [
    _RewardData(
      title: '10% off at Value Village',
      cost: 500,
      icon: Icons.local_offer,
      color: AppColors.resell,
      cardColor: AppColors.cardGreen,
    ),
    _RewardData(
      title: 'Free repair at Repair Café',
      cost: 800,
      icon: Icons.build_outlined,
      color: AppColors.repair,
      cardColor: AppColors.cardOrange,
    ),
    _RewardData(
      title: '\$5 off at ThredUp',
      cost: 300,
      icon: Icons.shopping_bag_outlined,
      color: AppColors.primary,
      cardColor: AppColors.cardPurple,
    ),
    _RewardData(
      title: 'Eco tote bag',
      cost: 600,
      icon: Icons.eco_outlined,
      color: AppColors.donate,
      cardColor: AppColors.cardBlue,
    ),
  ];

  final List<_BadgeData> _earnedBadges = const [
    _BadgeData(
      title: 'First Sort',
      icon: Icons.star,
      color: AppColors.recycle,
    ),
    _BadgeData(
      title: 'Eco Starter',
      icon: Icons.eco,
      color: AppColors.resell,
    ),
    _BadgeData(
      title: 'Streak 3',
      icon: Icons.local_fire_department,
      color: AppColors.accent,
    ),
    _BadgeData(
      title: 'Sharer',
      icon: Icons.share,
      color: AppColors.donate,
    ),
    _BadgeData(
      title: 'Recycler',
      icon: Icons.recycling,
      color: AppColors.repair,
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
              const SizedBox(height: 20),
              _buildPointsSummary(),
              const SizedBox(height: 28),
              _buildActiveChallenges(),
              const SizedBox(height: 28),
              _buildAvailableRewards(),
              const SizedBox(height: 28),
              _buildCompletedBadges(),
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
                'Challenges',
                style: GoogleFonts.alegreyaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Complete challenges, earn rewards!',
                style: GoogleFonts.alegreyaSans(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _streakDays++;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Figma.forest, Color(0xFF0C4435)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Figma.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department,
                    color: Colors.white, size: 22),
                const SizedBox(width: 6),
                Text(
                  '$_streakDays',
                  style: GoogleFonts.alegreyaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPointsSummary() {
    return Container(
      width: double.infinity,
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
      child: Row(
        children: [
          Expanded(
            child: _buildPointColumn(
              '$_totalPoints',
              'Total Points',
              Icons.emoji_events,
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: Colors.white.withValues(alpha: 0.3),
          ),
          Expanded(
            child: _buildPointColumn(
              '+$_weeklyPoints',
              'This Week',
              Icons.trending_up,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointColumn(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.alegreyaSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.alegreyaSans(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveChallenges() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _brandOrange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.flag_outlined,
                  color: _brandOrange, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Active Challenges',
              style: GoogleFonts.alegreyaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(_activeChallenges.length, (index) {
          final challenge = _activeChallenges[index];
          return Padding(
            padding: EdgeInsets.only(
                bottom: index < _activeChallenges.length - 1 ? 12 : 0),
            child: _buildChallengeCard(challenge),
          );
        }),
      ],
    );
  }

  Widget _buildChallengeCard(_ChallengeData challenge) {
    final progress = challenge.total > 0
        ? (challenge.progress / challenge.total).clamp(0.0, 1.0)
        : 0.0;
    final isComplete = challenge.progress >= challenge.total;

    return GestureDetector(
      onTap: () {
        if (!isComplete) {
          setState(() {
            final idx = _activeChallenges.indexOf(challenge);
            if (idx != -1) {
              final updated = _ChallengeData(
                title: challenge.title,
                progress: (challenge.progress + 1).clamp(0, challenge.total),
                total: challenge.total,
                points: challenge.points,
                icon: challenge.icon,
                color: challenge.color,
                cardColor: challenge.cardColor,
              );
              _activeChallenges[idx] = updated;
              if (updated.progress >= updated.total) {
                _totalPoints += challenge.points;
                _weeklyPoints += challenge.points;
              }
            }
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isComplete
              ? challenge.color.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: isComplete
              ? Border.all(color: challenge.color.withValues(alpha: 0.3))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: challenge.cardColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(challenge.icon, color: challenge.color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          challenge.title,
                          style: GoogleFonts.alegreyaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            decoration: isComplete
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _brandOrange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '+${challenge.points}pts',
                          style: GoogleFonts.alegreyaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _brandOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor:
                                challenge.color.withValues(alpha: 0.12),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(challenge.color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${challenge.progress}/${challenge.total}',
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (isComplete) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.check_circle,
                            color: challenge.color, size: 18),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableRewards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.card_giftcard,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Available Rewards',
              style: GoogleFonts.alegreyaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _rewards.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) => _buildRewardCard(_rewards[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildRewardCard(_RewardData reward) {
    final canRedeem = _totalPoints >= reward.cost;

    return GestureDetector(
      onTap: () {
        if (canRedeem) {
          setState(() {
            _totalPoints -= reward.cost;
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Redeemed: ${reward.title}',
                style: GoogleFonts.alegreyaSans(),
              ),
              backgroundColor: AppColors.resell,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: reward.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: reward.color.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: reward.color.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(reward.icon, color: reward.color, size: 22),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(
                reward.title,
                style: GoogleFonts.alegreyaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: canRedeem
                    ? reward.color.withValues(alpha: 0.15)
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${reward.cost} pts',
                textAlign: TextAlign.center,
                style: GoogleFonts.alegreyaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: canRedeem ? reward.color : AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedBadges() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.recycle.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.workspace_premium,
                  color: AppColors.recycle, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Earned Badges',
              style: GoogleFonts.alegreyaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: _earnedBadges.map((badge) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          badge.color.withValues(alpha: 0.2),
                          badge.color.withValues(alpha: 0.08),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: badge.color.withValues(alpha: 0.4),
                        width: 2,
                      ),
                    ),
                    child: Icon(badge.icon, color: badge.color, size: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    badge.title,
                    style: GoogleFonts.alegreyaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ChallengeData {
  final String title;
  final int progress;
  final int total;
  final int points;
  final IconData icon;
  final Color color;
  final Color cardColor;

  const _ChallengeData({
    required this.title,
    required this.progress,
    required this.total,
    required this.points,
    required this.icon,
    required this.color,
    required this.cardColor,
  });
}

class _RewardData {
  final String title;
  final int cost;
  final IconData icon;
  final Color color;
  final Color cardColor;

  const _RewardData({
    required this.title,
    required this.cost,
    required this.icon,
    required this.color,
    required this.cardColor,
  });
}

class _BadgeData {
  final String title;
  final IconData icon;
  final Color color;

  const _BadgeData({
    required this.title,
    required this.icon,
    required this.color,
  });
}
