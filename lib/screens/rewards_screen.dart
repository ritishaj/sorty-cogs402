import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/theme/figma.dart';

/// Points & rewards: balance, thrift-store coupons, badges and weekly goals.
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Figma.ink),
        title: Text('Points & rewards', style: Figma.heading(24)),
      ),
      body: StreamBuilder<RewardsState>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Couldn’t load your rewards.', style: Figma.body(15)));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Figma.lavenderDark));
          final s = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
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
              _section('Weekly goals', s.goals.isEmpty ? 'Say yes to a clear-out goal on Home to start.' : '${s.goalsCompleted} of ${s.goals.length} completed'),
              for (final g in s.goals) _goalTile(g),
            ],
          );
        },
      ),
    );
  }

  Widget _balance(RewardsState s) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: Figma.card(Figma.lavender, radius: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${s.balance} points', style: Figma.heading(34, weight: FontWeight.w700)),
        if (s.spent > 0) Text('${s.earned} earned · ${s.spent} spent', style: Figma.body(13, color: Figma.ink)),
        const SizedBox(height: 12),
        Text('How to earn', style: Figma.body(14, color: Figma.ink, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        _earnRow(Icons.qr_code_scanner, 'Check in at a drop-off spot', '+${RewardsService.pointsCheckIn} per item'),
        _earnRow(Icons.check_circle_outline, 'Mark an item done without a code', '+${RewardsService.pointsSelfReport} per item'),
        _earnRow(Icons.emoji_events_outlined, 'Reach your weekly clear-out goal', '+${RewardsService.pointsGoal}'),
        const SizedBox(height: 6),
        Text('Points come from finishing things, not from scanning.', style: Figma.body(12, color: Figma.ink)),
      ]),
    );
  }

  Widget _earnRow(IconData icon, String what, String pts) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Icon(icon, size: 18, color: Figma.ink),
          const SizedBox(width: 8),
          Expanded(child: Text(what, style: Figma.body(14, color: Figma.ink))),
          Text(pts, style: Figma.body(14, color: Figma.ink, weight: FontWeight.w700)),
        ]),
      );

  Widget _section(String title, String sub) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Figma.heading(22)),
          Text(sub, style: Figma.body(13, color: Figma.muted)),
        ]),
      );

  Widget _rewardTile(Reward r, int balance) {
    final canAfford = balance >= r.cost;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DDE6)),
      ),
      child: Row(children: [
        const Icon(Icons.local_offer_outlined, color: Figma.lavenderDark, size: 28),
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
          style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark),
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
              decoration: BoxDecoration(
                color: b.earned ? Figma.pink : const Color(0xFFF4F2F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(b.earned ? b.icon : Icons.lock_outline, size: 32, color: b.earned ? Figma.ink : Figma.muted),
                const SizedBox(height: 6),
                Text(b.title, style: Figma.body(13, color: b.earned ? Figma.ink : Figma.muted, weight: FontWeight.w700), textAlign: TextAlign.center),
                Text(b.how, style: Figma.body(10, color: Figma.muted), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ),
      ],
    );
  }

  Widget _goalTile(GoalResult g) {
    final status = g.met ? 'Completed ✓ +${RewardsService.pointsGoal} pts' : g.running ? 'In progress' : 'Missed';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(g.met ? Icons.emoji_events : Icons.emoji_events_outlined, color: g.met ? Figma.orange : Figma.muted),
      title: Text('Clear ${g.goal.target} things · week of ${shortDate(g.goal.startedAt)}', style: Figma.body(15, color: Figma.ink)),
      subtitle: Text('${g.done} cleared · $status', style: Figma.body(13)),
    );
  }
}
