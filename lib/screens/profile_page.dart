import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/services/share_helper.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/profile_setup.dart';
import 'package:sorty/screens/settings/settings_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/tap_card.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/screens/rewards_screen.dart';
import 'package:sorty/models/sort_record.dart';

/// Profile (Figma: "Profile").
class ProfilePage extends StatefulWidget {
  final AppUser user;
  const ProfilePage({super.key, required this.user});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int? _acceptedCount;
  double _kgDiverted = 0;
  int _hangers = 0;
  final Stream<RewardsState>? _rewards =
      FirebaseAuth.instance.currentUser == null ? null : RewardsService.watch(FirebaseAuth.instance.currentUser!.uid);

  @override
  void initState() {
    super.initState();
    _loadImpact();
  }

  @override
  void didUpdateWidget(ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) _loadImpact();
  }

  Future<void> _loadImpact() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final snapshot = await FirebaseFirestore.instance.collection('sorts').where('userId', isEqualTo: uid).get();
      final records = snapshot.docs.map(SortRecord.fromDoc).toList();
      final impact = ImpactService.completed(records);
      if (mounted) {
        setState(() {
          _acceptedCount = records.where((r) => r.isCompleted).length;
          _hangers = ImpactService.hangersFreed(records);
          _kgDiverted = impact.kgDiverted;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _acceptedCount = 0);
    }
  }

  Future<void> _invite(BuildContext context) => shareOrCopy(
        context,
        text: 'I’ve been using Sorty by @dreamstill to figure out what to do with clothes I don’t wear. Want to try it with me?',
      );

  void _editProfile() => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileSetupScreen(existing: widget.user)));

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final name = user.name != null && user.name!.isNotEmpty ? user.name! : 'Add your name';
    final count = _acceptedCount;
    final impact = count == null
        ? 'impact'
        : count == 0
            ? 'impact: nothing dropped off yet'
            : 'impact: ${ImpactEstimate.kg(_kgDiverted)} kg kept out of landfill · $_hangers hanger${_hangers == 1 ? '' : 's'} freed up';

    return Scaffold(
      backgroundColor: Figma.profileOrange,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadImpact,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              Align(alignment: Alignment.centerRight, child: ProfileAvatar(user: user)),
              const SizedBox(height: 16),
              Text('Profile', style: Figma.heading(30)),
              const SizedBox(height: 16),
              Material(
                color: Colors.white,
                elevation: Figma.cardElevation,
                shadowColor: Figma.shadow,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: _editProfile,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(name, style: Figma.heading(28)),
                          const SizedBox(height: 4),
                          Text(user.profileType ?? 'Profile type (organization / individual)', style: Figma.body(14, color: Figma.ink)),
                        ]),
                      ),
                      const Icon(Icons.person_outline, size: 56, color: Figma.ink),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const SectionHeading('About you'),
              _row(Icons.location_on_outlined, user.location?.isNotEmpty == true ? user.location! : 'location', _editProfile),
              const SectionHeading('Your progress'),
              _row(Icons.checkroom_outlined, impact, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()))),
              StreamBuilder<RewardsState>(
                stream: _rewards,
                builder: (context, snapshot) {
                  final s = snapshot.data;
                  return _row(
                    Icons.emoji_events_outlined,
                    s == null ? 'points & badges' : 'points: ${s.balance} · ${s.badgesEarned} badges · ${s.goalsCompleted} goals done',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardsScreen())),
                  );
                },
              ),
              const SectionHeading('More'),
              Builder(builder: (rowContext) => _row(Icons.add_circle_outline, 'invite friends', () => _invite(rowContext))),
              _row(Icons.facebook, 'connect your facebook', () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facebook connection isn’t part of this demo yet.')));
              }),
              _row(Icons.settings_outlined, 'settings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: Figma.shadow,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(children: [
              Icon(icon, size: 22, color: Figma.ink),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: Figma.body(16, color: Figma.ink))),
              const Icon(Icons.chevron_right_rounded, color: Figma.ink),
            ]),
          ),
        ),
      ),
    );
  }
}
