import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/services/share_helper.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/my_sorts.dart' show decisionColor;
import 'package:sorty/screens/profile_setup.dart';
import 'package:sorty/screens/public_profile.dart';
import 'package:sorty/services/profile_service.dart';
import 'package:sorty/screens/settings/settings_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/tap_card.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/screens/rewards_screen.dart';
import 'package:sorty/models/sort_record.dart';

/// Profile, laid out like `main`: a purple header with the person and their
/// numbers, then impact, a breakdown by decision, and links.
class ProfilePage extends StatefulWidget {
  final AppUser user;
  /// Public profiles. Tests pass a fake.
  final ProfileService profiles;
  const ProfilePage({super.key, required this.user, this.profiles = const ProfileService()});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int? _acceptedCount;
  ImpactEstimate _impact = const ImpactEstimate(kgDiverted: 0, co2Kg: 0, waterLitres: 0);
  int _hangers = 0;
  /// Finished items for each decision.
  Map<String, int> _byDecision = const {};
  final Stream<RewardsState>? _rewards =
      FirebaseAuth.instance.currentUser == null ? null : RewardsService.watch(FirebaseAuth.instance.currentUser!.uid);

  @override
  void initState() {
    super.initState();
    _loadImpact();
    widget.profiles.get(widget.user.uid).then((p) {
      if (mounted) setState(() => _public = (loaded: true, profile: p));
    });
  }

  /// The public profile, once looked up.
  ({bool loaded, PublicProfile? profile}) _public = (loaded: false, profile: null);

  Future<void> _editPublic() async {
    final u = widget.user;
    final current = _public.profile;
    final edited = await showModalBottomSheet<PublicProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => PublicProfileSheet(
        initial: PublicProfile(
          uid: u.uid,
          name: current?.name ?? PublicProfile.firstName(u.name),
          about: current?.about,
          since: current?.since,
          // Photo and type always come from the main profile.
          photoUrl: u.profileImageUrl,
          profileType: u.profileType,
        ),
      ),
    );
    if (edited == null || !mounted) return;
    final ok = await widget.profiles.publish(edited);
    if (!mounted) return;
    if (ok) setState(() => _public = (loaded: true, profile: edited));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Your public profile is on.' : 'Couldn’t save. Check your connection.')));
  }

  Future<void> _hidePublic() async {
    final ok = await widget.profiles.remove(widget.user.uid);
    if (!mounted) return;
    if (ok) setState(() => _public = (loaded: true, profile: null));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Public profile off. Your items now show as “${PublicProfile.anonymous}”.' : 'Couldn’t save. Check your connection.'),
    ));
  }

  /// Opt-in: what people see on items you list.
  Widget _publicCard() {
    final p = _public.profile;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 12),
      decoration: softCardDecoration(radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Material(
          type: MaterialType.transparency,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: p != null,
            onChanged: !_public.loaded ? null : (on) => on ? _editPublic() : _hidePublic(),
            activeThumbColor: Figma.lavenderDark,
            title: Text('Public profile', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
            subtitle: Text(
              p == null
                  ? 'Off. Items you list show as “${PublicProfile.anonymous}”.'
                  : 'On. People see your name, photo and other items.',
              style: Figma.body(13),
            ),
          ),
        ),
        if (p != null)
          Row(children: [
            PersonAvatar(profile: p, size: 32),
            const SizedBox(width: 10),
            Expanded(child: Text('Shown as ${p.name}', style: Figma.body(14, color: Figma.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
            TextButton(onPressed: _editPublic, child: Text('Edit', style: Figma.body(14, color: Figma.lavenderDark, weight: FontWeight.w700))),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PublicProfileScreen(uid: widget.user.uid, profiles: widget.profiles))),
              child: Text('View', style: Figma.body(14, color: Figma.lavenderDark, weight: FontWeight.w700)),
            ),
          ]),
      ]),
    );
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
      final done = records.where((r) => r.isCompleted).toList();
      if (mounted) {
        setState(() {
          _acceptedCount = done.length;
          _hangers = ImpactService.hangersFreed(records);
          _impact = ImpactService.completed(records);
          _byDecision = {for (final d in _decisions) d.$1: done.where((r) => r.finalDecision == d.$1).length};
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
  void _openStats() => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()));
  void _openRewards() => Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardsScreen()));

  static const _decisions = [
    ('Resell', Icons.sell_outlined),
    ('Donate', Icons.volunteer_activism_outlined),
    ('Recycle', Icons.recycling),
    ('Repair', Icons.build_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      backgroundColor: Figma.page,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadImpact,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Semantics(header: true, child: Text('Profile', style: Figma.heading(30))),
              const SizedBox(height: 14),
              _header(user),
              const SizedBox(height: 18),
              _impactCard(),
              const SizedBox(height: 14),
              _breakdown(),
              const SectionHeading('About you'),
              _row(Icons.location_on_outlined, user.location?.isNotEmpty == true ? user.location! : 'Add your location', 'Tap to edit your profile', Figma.lavenderDark, _editProfile),
              _publicCard(),
              const SectionHeading('Activities'),
              StreamBuilder<RewardsState>(
                stream: _rewards,
                builder: (context, snapshot) {
                  final s = snapshot.data;
                  return _row(
                    Icons.emoji_events_outlined,
                    'Points & rewards',
                    s == null ? 'Points, badges and goals' : '${s.balance} points · ${s.badgesEarned} badges · ${s.goalsCompleted} goals done',
                    Figma.orangeText,
                    _openRewards,
                  );
                },
              ),
              Builder(builder: (rowContext) => _row(Icons.add_circle_outline, 'Invite friends', 'Share Sorty with someone', const Color(0xFF4C8059), () => _invite(rowContext))),
              _row(Icons.facebook, 'Connect your Facebook', 'Not part of this demo yet', const Color(0xFF4376BA), () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facebook connection isn’t part of this demo yet.')));
              }),
              const SizedBox(height: 8),
              _row(Icons.settings_outlined, 'Settings', 'Help, terms and log out', Figma.inkSoft, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            ],
          ),
        ),
      ),
    );
  }

  /// Purple header: photo, name, profile type, and three numbers.
  Widget _header(AppUser user) {
    final hasName = user.name != null && user.name!.isNotEmpty;
    final url = user.profileImageUrl;
    Widget placeholder() => Container(color: Colors.white.withValues(alpha: 0.2), child: const Icon(Icons.person, color: Colors.white, size: 36));
    return Container(
      decoration: BoxDecoration(
        gradient: Figma.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Figma.lavenderDark.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            onTap: _editProfile,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
              child: Row(children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 3)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: url != null && url.isNotEmpty
                        ? CachedNetworkImage(imageUrl: url, fit: BoxFit.cover, placeholder: (_, __) => placeholder(), errorWidget: (_, __, ___) => placeholder())
                        : placeholder(),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(hasName ? user.name! : 'Add your name', style: Figma.heading(26, color: Colors.white, weight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(user.profileType ?? 'Profile type (organization / individual)', style: Figma.body(14, color: Colors.white, weight: FontWeight.w500)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Text(hasName ? 'Edit' : 'Set up', style: Figma.body(14, color: Figma.lavenderDark, weight: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 18),
          child: StreamBuilder<RewardsState>(
            stream: _rewards,
            builder: (context, snapshot) {
              final divider = Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.35));
              return Row(children: [
                _headerStat(_acceptedCount == null ? '–' : '$_acceptedCount', 'Items done', Icons.checkroom),
                divider,
                _headerStat(snapshot.data == null ? '–' : '${snapshot.data!.balance}', 'Points', Icons.star_rounded),
                divider,
                _headerStat('${ImpactEstimate.kg(_impact.kgDiverted)} kg', 'Kept out', Icons.eco_outlined),
              ]);
            },
          ),
        ),
      ]),
    );
  }

  Widget _headerStat(String value, String label, IconData icon) => Expanded(
        child: Column(children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: Figma.heading(22, color: Colors.white, weight: FontWeight.w700))),
          Text(label, style: Figma.body(13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      );

  /// `main`'s green "environmental impact" card, with Sorty's real estimates.
  Widget _impactCard() {
    final none = _acceptedCount == 0;
    return TapCard(
      color: Figma.mint,
      padding: const EdgeInsets.all(18),
      onTap: _openStats,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.eco_outlined, color: Figma.greenText, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text('Your impact', style: Figma.heading(20))),
        ]),
        const SizedBox(height: 12),
        if (_acceptedCount == null && FirebaseAuth.instance.currentUser != null)
          // Same height as the numbers, so the card doesn't change size when they arrive.
          const LoadingBlock(
            label: 'Loading your impact',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Skeleton(height: 58, color: Colors.white),
              SizedBox(height: 8),
              Skeleton(height: 14, width: 220, color: Colors.white),
            ]),
          )
        else if (none)
          Text('Nothing dropped off yet. Your impact shows up here once you do.', style: Figma.body(15, color: Figma.ink))
        else ...[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _metric('${ImpactEstimate.kg(_impact.kgDiverted)} kg', 'kept out of landfill', Icons.delete_outline),
            _metric('$_hangers', _hangers == 1 ? 'hanger freed' : 'hangers freed', Icons.checkroom_outlined),
            _metric('${ImpactEstimate.kg(_impact.co2Kg)} kg', 'CO₂e saved', Icons.co2),
          ]),
          const SizedBox(height: 8),
          Text('Estimates. Tap to see how they’re worked out.', style: Figma.body(12, color: Figma.ink)),
        ],
      ]),
    );
  }

  Widget _metric(String value, String label, IconData icon) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: Figma.greenText, size: 18),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: Figma.heading(19, weight: FontWeight.w700))),
          LinesText(label, style: Figma.body(12, color: Figma.ink)),
        ]),
      );

  /// How many finished items went each way, as `main`'s four small tiles.
  Widget _breakdown() {
    return Row(children: [
      for (final (i, d) in _decisions.indexed) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            label: '${d.$1}: ${_byDecision[d.$1] ?? 0}',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              decoration: softCardDecoration(radius: 14),
              child: Column(children: [
                Icon(d.$2, color: decisionColor(d.$1), size: 20),
                const SizedBox(height: 4),
                Text('${_byDecision[d.$1] ?? 0}', style: Figma.heading(22, weight: FontWeight.w700)),
                FittedBox(fit: BoxFit.scaleDown, child: Text(d.$1, style: Figma.body(13, color: Figma.ink))),
              ]),
            ),
          ),
        ),
      ],
    ]);
  }

  /// A white link card with a tinted icon, as on `main`.
  Widget _row(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LinkCard(icon: icon, title: title, subtitle: subtitle, color: color, onTap: onTap),
    );
  }
}
