import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/rewards_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';

/// Home (Figma: "Home"): sort or open the map, plus the clear-out nudge,
/// drop-off reminder, impact so far and the next DreamStill event.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userData});
  final AppUser? userData;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  late final Stream<List<SortRecord>>? _stream = _uid == null ? null : SortService.userSortRecords(_uid);
  late final Stream<RewardsState>? _rewards = _uid == null ? null : RewardsService.watch(_uid);
  /// Set once the participant answers the nudge, before the user doc reloads.
  ClearOutGoal? _localGoal;
  int _target = 5;
  bool _editingGoal = false;
  /// "Set a goal" was tapped after saying Not now, so show the picker again.
  bool _reopenNudge = false;
  bool _interested = false;

  ClearOutGoal? get _goal => _localGoal ?? widget.userData?.clearOutGoal;

  Future<void> _answerNudge(SeasonalNudge nudge, bool yes) async {
    final goal = ClearOutGoal(target: _target, startedAt: DateTime.now(), status: yes ? 'accepted' : 'dismissed');
    setState(() {
      _localGoal = goal;
      _reopenNudge = false;
    });
    if (_uid != null) await UserService.saveClearOutGoal(_uid, target: _target, status: goal.status, season: nudge.season);
  }

  /// Change this week's target (same week), or stop the goal altogether.
  Future<void> _changeGoal(ClearOutGoal goal, {int? target, bool cancel = false}) async {
    setState(() {
      _localGoal = cancel ? goal.copyWith(status: 'cancelled') : goal.copyWith(target: target);
      _editingGoal = false;
    });
    if (_uid != null) await UserService.updateClearOutGoal(_uid, goal, target: target, cancel: cancel);
  }

  Future<void> _interestedIn(DemoEvent e) async {
    setState(() => _interested = true);
    if (_uid != null) UserService.saveEventInterest(_uid, e.id);
    await launchUrl(
      googleCalendarUrl(title: e.title, start: e.start, end: e.end, details: e.details, location: e.place),
      mode: LaunchMode.externalApplication,
    );
  }

  void _openBag() => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClearOutBagScreen()));

  @override
  Widget build(BuildContext context) {
    final name = widget.userData?.name;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<List<SortRecord>>(
          stream: _stream,
          builder: (context, snapshot) {
            final records = snapshot.data ?? const <SortRecord>[];
            final bag = records.where((r) => r.inBag).toList();
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          // App title, so it's clear which app this is (P6 asked for clearer branding).
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text('Sorty', style: Figma.heading(34, color: Figma.lavenderDark, weight: FontWeight.w700)),
                            ),
                          ),
                          ProfileAvatar(user: widget.userData),
                        ]),
                        const SizedBox(height: 16),
                        Text.rich(
                          TextSpan(children: [
                            const TextSpan(text: 'Welcome back'),
                            if (name != null && name.isNotEmpty) ...[
                              const TextSpan(text: ', '),
                              TextSpan(text: name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                            const TextSpan(text: '!'),
                          ]),
                          style: Figma.heading(28),
                        ),
                        const SizedBox(height: 16),
                        ..._reminder(bag),
                        // Near the top, so a bag with items in it is easy to find.
                        if (bag.isNotEmpty) ...[
                          _ActionCard(
                            color: Figma.peach,
                            title: 'My clear-out bag',
                            body: '${bag.length} item${bag.length == 1 ? '' : 's'} ready to go. See them on one trip and plan your drop-off.',
                            icon: Icons.shopping_bag_outlined,
                            onTap: _openBag,
                          ),
                          const SizedBox(height: 14),
                        ],
                        _goalOrNudge(records),
                        const SizedBox(height: 20),
                        Text('How can we help you today?', style: Figma.body(17, color: Figma.ink)),
                        const SizedBox(height: 16),
                        _ActionCard(
                          color: Figma.pink,
                          title: 'Sort my clothes!',
                          body: 'Tell us about an item you’re done with, and we’ll suggest what you can do with it.',
                          icon: Icons.sync_rounded,
                          onTap: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.sortTab),
                        ),
                        const SizedBox(height: 14),
                        _impactCard(records),
                        const SizedBox(height: 14),
                        if (bag.isEmpty) ...[
                          _ActionCard(
                            color: Figma.peach,
                            title: 'Show me the map',
                            body: 'Thrift stores, consignment stores and recycling spots in Vancouver.',
                            icon: Icons.map_outlined,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen())),
                          ),
                          const SizedBox(height: 14),
                        ],
                        _pointsCard(),
                        const SizedBox(height: 14),
                        _eventCard(upcomingSwapEvent(DateTime.now())),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Image.asset('assets/img/home.png', width: double.infinity, fit: BoxFit.fitWidth),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// In-app reminder on (or after) the planned drop-off day.
  List<Widget> _reminder(List<SortRecord> bag) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = bag.where((r) => r.plannedDropoffAt != null && r.plannedDropoffAt!.isBefore(today.add(const Duration(days: 1)))).toList();
    if (due.isEmpty) return const [];
    final isToday = !due.first.plannedDropoffAt!.isBefore(today);
    return [
      Material(
        color: Figma.orange,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: const Icon(Icons.notifications_active_outlined, color: Figma.ink, size: 30),
          title: Text(isToday ? 'Today’s your drop-off day!' : 'Still in the bag', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
          subtitle: Text(
            isToday
                ? '${due.length} item${due.length == 1 ? '' : 's'} to drop off. Check in at each stop.'
                : 'You planned ${shortDate(due.first.plannedDropoffAt!)}. Pick a new day?',
            style: Figma.body(13, color: Figma.ink),
          ),
          trailing: const Icon(Icons.chevron_right, color: Figma.ink),
          onTap: _openBag,
        ),
      ),
      const SizedBox(height: 14),
    ];
  }

  Widget _goalOrNudge(List<SortRecord> records) {
    final goal = _goal;
    if (goal != null && goal.isActive) {
      final done = RewardsService.checkInsBetween(records, goal.startedAt);
      final reached = done >= goal.target;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: Figma.card(Figma.cream, radius: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(reached ? 'Goal reached! 🎉 +${RewardsService.pointsGoal} points' : 'This week’s clear-out', style: Figma.heading(20)),
          const SizedBox(height: 4),
          Text('$done of ${goal.target} things checked in', style: Figma.body(15, color: Figma.ink)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (done / goal.target).clamp(0, 1).toDouble(),
              minHeight: 10,
              color: Figma.lavenderDark,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text('Things count when you check in with the QR code at the drop-off spot.', style: Figma.body(12, color: Figma.muted)),
          if (!reached && !_editingGoal)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _editingGoal = true),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.edit_outlined, size: 18, color: Figma.ink),
                label: Text('Change goal', style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600)),
              ),
            ),
          if (!reached && _editingGoal) ..._goalEditor(goal, done),
        ]),
      );
    }
    // After "Not now", keep a small card so they can still pick a goal later.
    if (goal != null && goal.hidesNudge && !_reopenNudge) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: Figma.card(Figma.lavender, radius: 18),
        child: Row(children: [
          Expanded(child: Text('No goal this week. Change your mind?', style: Figma.body(15, color: Figma.ink))),
          TextButton(
            onPressed: () => setState(() => _reopenNudge = true),
            child: Text('Set a goal', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
          ),
        ]),
      );
    }

    final nudge = seasonalNudge(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.card(Figma.lavender, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(nudge.title, style: Figma.heading(22)),
        const SizedBox(height: 4),
        Text(nudge.body, style: Figma.body(14, color: Figma.ink)),
        const SizedBox(height: 10),
        Text('Want to clear $_target things this week?', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final n in const [3, 5, 10])
            ChoiceChip(
              label: Text('$n'),
              selected: _target == n,
              showCheckmark: false,
              onSelected: (_) => setState(() => _target = n),
              labelStyle: Figma.body(14, color: Figma.ink),
              selectedColor: Colors.white,
              backgroundColor: Figma.lavender,
              side: BorderSide(color: _target == n ? Figma.ink : Figma.lavenderDark),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          FilledButton(
            onPressed: () => _answerNudge(nudge, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('Let’s do it', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _answerNudge(nudge, false),
            child: Text('Not now', style: Figma.body(15, color: Figma.ink)),
          ),
        ]),
      ]),
    );
  }

  List<Widget> _goalEditor(ClearOutGoal goal, int done) => [
        const SizedBox(height: 10),
        Text('How many things this week?', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          for (final n in const [3, 5, 10])
            ChoiceChip(
              label: Text('$n'),
              selected: goal.target == n,
              showCheckmark: false,
              // Can't drop the goal to what's already done and claim the bonus.
              onSelected: n == goal.target || n <= done ? null : (_) => _changeGoal(goal, target: n),
              labelStyle: Figma.body(14, color: n <= done && n != goal.target ? Figma.muted : Figma.ink),
              selectedColor: Colors.white,
              backgroundColor: Figma.cream,
              side: BorderSide(color: goal.target == n ? Figma.ink : Figma.lavenderDark),
            ),
        ]),
        if (done > 0) Text('Your goal has to be more than what you’ve already checked in ($done).', style: Figma.body(12, color: Figma.muted)),
        const SizedBox(height: 4),
        Row(children: [
          TextButton(
            onPressed: () => setState(() => _editingGoal = false),
            child: Text('Keep it', style: Figma.body(14, color: Figma.ink)),
          ),
          TextButton(
            onPressed: () => _changeGoal(goal, cancel: true),
            child: Text('Stop this goal', style: Figma.body(14, color: Figma.orange, weight: FontWeight.w600)),
          ),
        ]),
      ];

  Widget _impactCard(List<SortRecord> records) {
    final impact = ImpactService.completed(records);
    final hangers = ImpactService.hangersFreed(records);
    final none = impact.kgDiverted == 0;
    return Material(
      color: Figma.cream,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your impact', style: Figma.heading(20)),
            const SizedBox(height: 4),
            Text(
              none
                  ? 'Your impact shows up here once you drop something off.'
                  : '${ImpactEstimate.kg(impact.kgDiverted)} kg kept out of landfill · $hangers hanger${hangers == 1 ? '' : 's'} freed up',
              style: Figma.body(16, color: Figma.ink, weight: none ? FontWeight.w400 : FontWeight.w600),
            ),
            if (!none && impact.co2Kg > 0)
              Text('About ${ImpactEstimate.kg(impact.co2Kg)} kg CO₂e saved', style: Figma.body(13)),
          ]),
        ),
      ),
    );
  }

  Widget _pointsCard() {
    return StreamBuilder<RewardsState>(
      stream: _rewards,
      builder: (context, snapshot) {
        final s = snapshot.data;
        final next = s == null
            ? null
            : RewardsService.rewards.where((r) => r.cost > s.balance).fold<Reward?>(null, (a, r) => a == null || r.cost < a.cost ? r : a);
        return Material(
          color: Figma.lavender,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardsScreen())),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Points & rewards', style: Figma.heading(20)),
                    const SizedBox(height: 4),
                    Text(
                      s == null ? 'Earn points by dropping things off.' : '${s.balance} points · ${s.badgesEarned} badge${s.badgesEarned == 1 ? '' : 's'} · ${s.goalsCompleted} goal${s.goalsCompleted == 1 ? '' : 's'} done',
                      style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600),
                    ),
                    Text(RewardsService.pointsHelp, style: Figma.body(12, color: Figma.ink)),
                    if (next != null)
                      Text('${next.cost - s!.balance} more for ${next.title.toLowerCase()} at ${next.store}', style: Figma.body(13, color: Figma.ink)),
                  ]),
                ),
                const Icon(Icons.local_offer_outlined, size: 40, color: Figma.ink),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _eventCard(DemoEvent e) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Figma.lavender, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Coming up', style: Figma.body(12, color: Figma.muted)),
        Text(e.title, style: Figma.heading(20)),
        const SizedBox(height: 4),
        Text('${shortDate(e.start)}, ${shortTime(e.start)}–${shortTime(e.end)}', style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600)),
        Text(e.place, style: Figma.body(13)),
        const SizedBox(height: 4),
        Text(e.details, style: Figma.body(13)),
        const SizedBox(height: 10),
        _interested
            ? Text('See you there! It’s in your calendar.', style: Figma.body(14, color: const Color(0xFF5E9E6E), weight: FontWeight.w600))
            : OutlinedButton.icon(
                onPressed: () => _interestedIn(e),
                icon: const Icon(Icons.event_available_outlined, size: 18),
                label: Text('I’m interested', style: Figma.body(15, color: Figma.ink)),
                style: OutlinedButton.styleFrom(foregroundColor: Figma.ink),
              ),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.color, required this.title, required this.body, required this.icon, required this.onTap});
  final Color color;
  final String title;
  final String body;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Figma.heading(22)),
                    const SizedBox(height: 6),
                    Text(body, style: Figma.body(14)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, size: 48, color: Figma.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small round avatar in the top-right corner; opens the Profile tab.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.user});
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final url = user?.profileImageUrl;
    return GestureDetector(
      onTap: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.profileTab),
      child: CircleAvatar(
        radius: 18,
        backgroundColor: Figma.pink,
        backgroundImage: url != null && url.isNotEmpty ? CachedNetworkImageProvider(url) : null,
        child: url == null || url.isEmpty ? const Icon(Icons.person, size: 20, color: Figma.ink) : null,
      ),
    );
  }
}
