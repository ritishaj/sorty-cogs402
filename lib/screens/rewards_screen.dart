import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Points & rewards: balance, thrift-store coupons, badges and clear-out goals.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});
  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  late final Stream<RewardsState>? _stream = _uid == null ? null : RewardsService.watch(_uid);
  String? _redeeming;

  Future<void> _redeem(Reward reward) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Use ${reward.cost} points?', style: Figma.heading(22)),
        content: Text('${reward.title} at ${reward.store}.', style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark),
            child: const Text('Get coupon'),
          ),
        ],
      ),
    );
    if (yes != true || _uid == null || !mounted) return;
    setState(() => _redeeming = reward.id);
    final ok = await RewardsService.redeem(_uid, reward);
    if (!mounted) return;
    setState(() => _redeeming = null);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Coupon added to “My coupons” below.' : 'Couldn’t redeem. Check your connection.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: StreamBuilder<RewardsState>(
        stream: _stream,
        builder: (context, snapshot) {
          const header = PageHeader('Points & rewards', subtitle: 'Coupons, badges and goals', icon: Icons.local_offer_outlined);
          if (snapshot.hasError) {
            return ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [header, Text('Couldn’t load your rewards.', style: Figma.body(15))]);
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Figma.lavenderDark));
          final s = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              header,
              _balance(s),
              const SizedBox(height: 22),
              _section('Thrift-store coupons', 'Sample rewards for the demo. Not redeemable in real stores.'),
              for (final r in RewardsService.rewards) _rewardTile(r, s.balance),
              if (s.redemptions.isNotEmpty) ...[
                const SizedBox(height: 18),
                _section('My coupons', 'Show the code at the counter.'),
                for (final r in s.redemptions) _couponTile(r),
              ],
              const SizedBox(height: 22),
              _section('Badges', '${s.badgesEarned} of ${s.badges.length} earned'),
              const SizedBox(height: 4),
              _badgeGrid(s.badges),
              const SizedBox(height: 22),
              _section('Clear-out goals', s.goals.isEmpty ? 'Say yes to a clear-out goal on Home to start.' : '${s.goalsCompleted} of ${s.goals.length} completed'),
              for (final g in s.goals) _goalTile(g),
            ],
          );
        },
      ),
    );
  }

  Widget _balance(RewardsState s) {
    // `main`'s purple header card, with the three numbers along the bottom.
    final divider = Container(width: 1, height: 34, color: Colors.white.withValues(alpha: 0.35));
    Widget stat(String value, String label) => Expanded(
          child: Column(children: [
            Text(value, style: Figma.heading(22, color: Colors.white, weight: FontWeight.w700)),
            Text(label, style: Figma.body(13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        );
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: Figma.heroGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Figma.lavenderDark.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('${s.balance} points', style: Figma.heading(34, color: Colors.white, weight: FontWeight.w700))),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.star_rounded, color: Colors.white, size: 28),
            ),
          ]),
          if (s.spent > 0) Text('${s.earned} earned · ${s.spent} spent', style: Figma.body(14, color: Colors.white)),
          const SizedBox(height: 16),
          Row(children: [
            stat('${s.badgesEarned}', 'Badges'),
            divider,
            stat('${s.goalsCompleted}', 'Goals done'),
            divider,
            stat('${s.redemptions.length}', 'Coupons'),
          ]),
        ]),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: softCardDecoration(radius: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('How to earn', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          _earnRow(Icons.qr_code_scanner, 'Check in at a drop-off spot', '+${RewardsService.pointsCheckIn} per item'),
          _earnRow(Icons.emoji_events_outlined, 'Reach your clear-out goal in QR check-ins', '+${RewardsService.pointsGoal}'),
          _earnRow(Icons.flag_outlined, 'Reach a goal of 1', '+${RewardsService.pointsGoalOfOne}'),
          const SizedBox(height: 6),
          Text(
            'For every item you drop off and check in, you get points. Points can be used to claim the rewards below. '
            'Marking an item done without a check-in earns no points.',
            style: Figma.body(13),
          ),
        ]),
      ),
    ]);
  }

  Widget _earnRow(IconData icon, String what, String pts) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          IconBadge(icon, size: 34),
          const SizedBox(width: 10),
          Expanded(child: Text(what, style: Figma.body(14, color: Figma.ink))),
          Text(pts, style: Figma.body(14, color: Figma.ink, weight: FontWeight.w700)),
        ]),
      );

  Widget _section(String title, String sub) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(title, style: Figma.heading(22, weight: FontWeight.w700))),
          Text(sub, style: Figma.body(13, color: Figma.muted)),
        ]),
      );

  Widget _rewardTile(Reward r, int balance) {
    final canAfford = balance >= r.cost;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: softCardDecoration(radius: 16),
      child: Row(children: [
        const IconBadge(Icons.local_offer_outlined, color: Figma.orangeText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
            Text(r.store, style: Figma.body(13)),
            if (!canAfford) Text('${r.cost - balance} more points to go', style: Figma.body(12, color: Figma.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: canAfford && _redeeming == null ? () => _redeem(r) : null,
          style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: _redeeming == r.id
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('${r.cost} pts'),
        ),
      ]),
    );
  }

  Widget _couponTile(Redemption r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: Figma.card(Figma.cream, radius: 16),
      child: Row(children: [
        const IconBadge(Icons.confirmation_number_outlined, color: Figma.orangeText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
            Text(r.store, style: Figma.body(13)),
            const SizedBox(height: 4),
            SelectableText(r.code, style: Figma.body(18, color: Figma.ink, weight: FontWeight.w700)),
          ]),
        ),
        IconButton(
          tooltip: 'Copy code',
          icon: const Icon(Icons.copy, color: Figma.ink),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: r.code));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied')));
          },
        ),
      ]),
    );
  }

  Widget _badgeGrid(List<AchievementBadge> badges) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.8,
      children: [
        for (final b in badges)
          Semantics(
            label: '${b.title}, ${b.earned ? 'earned' : 'not earned yet: ${b.how}'}',
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: b.earned
                  ? BoxDecoration(color: Figma.lilac, borderRadius: BorderRadius.circular(16), border: Border.all(color: Figma.lavender))
                  : BoxDecoration(color: const Color(0xFFF1EEF4), borderRadius: BorderRadius.circular(16)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                b.earned ? IconBadge(b.icon, size: 42) : const Icon(Icons.lock_outline, size: 32, color: Figma.muted),
                const SizedBox(height: 6),
                Text(b.title, style: Figma.body(13, color: b.earned ? Figma.ink : Figma.muted, weight: FontWeight.w700), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                LinesText(b.how, style: Figma.body(10, color: Figma.muted), textAlign: TextAlign.center),
              ]),
            ),
          ),
      ],
    );
  }

  Widget _goalTile(GoalResult g) {
    final status = g.met ? 'Completed ✓ +${g.points} pts' : g.running ? 'In progress' : 'Missed';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: softCardDecoration(radius: 16),
      child: Row(children: [
        IconBadge(g.met ? Icons.emoji_events : Icons.emoji_events_outlined, color: g.met ? Figma.orangeText : Figma.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Clear ${g.goal.target} thing${g.goal.target == 1 ? '' : 's'} · ${g.goal.isSeason ? 'season' : 'week'} from ${shortDate(g.goal.startedAt)}', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
            Text('${g.done} checked in · $status', style: Figma.body(13)),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: (g.done / g.goal.target).clamp(0, 1).toDouble(), minHeight: 6, color: Figma.lavenderDark, backgroundColor: Figma.lilac),
            ),
          ]),
        ),
      ]),
    );
  }
}
