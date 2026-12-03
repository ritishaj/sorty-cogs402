import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/chat.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/rewards_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/claim_service.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/tap_card.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Home (Figma: "Home"): sort or open the map, plus the clear-out nudge,
/// drop-off reminder, impact so far and the next DreamStill event.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userData, this.chats = const ChatService()});
  final AppUser? userData;
  /// Messages, for the header button. Tests pass a fake.
  final ChatService chats;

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
  String _period = ClearOutGoal.week;
  bool _editingGoal = false;
  /// "Set a goal" was tapped after saying Not now, so show the picker again.
  bool _reopenNudge = false;
  bool _interested = false;

  ClearOutGoal? get _goal => _localGoal ?? widget.userData?.clearOutGoal;

  Future<void> _answerNudge(SeasonalNudge nudge, bool yes) async {
    final goal = ClearOutGoal(target: _target, startedAt: DateTime.now(), status: yes ? 'accepted' : 'dismissed', period: _period);
    setState(() {
      _localGoal = goal;
      _reopenNudge = false;
    });
    if (_uid != null) await UserService.saveClearOutGoal(_uid, target: _target, status: goal.status, season: nudge.season, period: _period);
  }

  /// Change the goal's target (same start and length), or stop it altogether.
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
    return Scaffold(
      backgroundColor: Figma.page,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<List<SortRecord>>(
          stream: _stream,
          builder: (context, snapshot) {
            // Until the first data arrives, hold the page's shape with grey
            // blocks, then draw it once (no cards popping in and pushing others down).
            if (_stream != null && !snapshot.hasData && !snapshot.hasError) return _loading();
            final records = snapshot.data ?? const <SortRecord>[];
            final bag = records.where((r) => r.inBag).toList();
            final claimed = ClaimService.needsDropOff(records);
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _header(),
                        const SizedBox(height: 20),
                        ..._reminder(bag),
                        // Someone is waiting on them, so this goes first.
                        for (final r in claimed) ...[
                          _ActionCard(
                            color: Figma.sky,
                            title: 'Someone claimed your ${r.name ?? r.itemType?.toLowerCase() ?? 'item'}',
                            body: 'Leave it at ${r.claimHub ?? 'a partner hub'}'
                                '${r.claimExpiresAt == null ? '' : ' by ${shortDate(r.claimExpiresAt!)}'}. Tap for the handover code.',
                            icon: Icons.handshake_outlined,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortDetailScreen(record: r))),
                          ),
                          const SizedBox(height: 14),
                        ],
                        const _SortHero(),
                        const SizedBox(height: 14),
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
                        const SizedBox(height: 14),
                        const SectionHeading('Quick actions'),
                        _quickActions(),
                        const SizedBox(height: 20),
                        const _TipBanner(),
                        const SizedBox(height: 14),
                        const SectionHeading('Your progress'),
                        _impactCard(records),
                        const SizedBox(height: 14),
                        _pointsCard(),
                        const SizedBox(height: 14),
                        ..._recentItems(records),
                        const SectionHeading('Coming up'),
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

  /// The page's outline while the first data loads: header, the purple
  /// banner, the goal card and the shortcut tiles.
  Widget _loading() {
    Widget tile() => const Expanded(child: Skeleton(height: 112, radius: 18));
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(),
        const SizedBox(height: 20),
        LoadingBlock(
          label: 'Loading your home page',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Skeleton(height: 270, radius: 24, color: Figma.lavenderDark.withValues(alpha: 0.18)),
            const SizedBox(height: 14),
            const Skeleton(height: 120, radius: 18),
            const SizedBox(height: 22),
            const Skeleton(height: 22, width: 150),
            const SizedBox(height: 14),
            Row(children: [tile(), const SizedBox(width: 12), tile()]),
            const SizedBox(height: 12),
            Row(children: [tile(), const SizedBox(width: 12), tile()]),
          ]),
        ),
      ]),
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
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _openBag,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.notifications_active_outlined, color: Figma.orangeText, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isToday ? 'Today’s your drop-off day!' : 'Still in the bag', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
                  Text(
                    isToday
                        ? '${due.length} item${due.length == 1 ? '' : 's'} to drop off. Check in at each stop.'
                        : 'You planned ${shortDate(due.first.plannedDropoffAt!)}. Pick a new day?',
                    style: Figma.body(13, color: Figma.ink),
                  ),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Figma.ink),
            ]),
          ),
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
        decoration: softCardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconBadge(reached ? Icons.emoji_events : Icons.flag_outlined, color: Figma.orangeText, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                reached ? 'Goal reached! 🎉 +${RewardsService.goalPoints(goal.target)} points' : goal.isSeason ? 'This season’s clear-out' : 'This week’s clear-out',
                style: Figma.heading(20),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text(
            '$done of ${goal.target} ${_things(goal.target)} checked in${goal.isSeason ? ' · until ${shortDate(goal.endsAt)}' : ''}',
            style: Figma.body(15, color: Figma.ink),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (done / goal.target).clamp(0, 1).toDouble(),
              minHeight: 10,
              color: Figma.lavenderDark,
              backgroundColor: Figma.lilac,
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
        decoration: Figma.card(Figma.lilac, radius: 18),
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
      decoration: Figma.card(Figma.lilac, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.wb_sunny_outlined, color: Figma.lavenderDark, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(nudge.title, style: Figma.heading(22))),
        ]),
        const SizedBox(height: 4),
        const SizedBox(height: 4),
        Text(nudge.body, style: Figma.body(14, color: Figma.ink)),
        const SizedBox(height: 10),
        // One line that shrinks a little if it doesn't fit, so switching
        // week/season or the number never changes the card's height.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'Want to clear $_target ${_things(_target)} ${_period == ClearOutGoal.season ? 'this season' : 'this week'}?',
            style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700),
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in const [ClearOutGoal.week, ClearOutGoal.season])
            ChoiceChip(
              label: Text(p == ClearOutGoal.week ? 'This week' : 'This season'),
              selected: _period == p,
              showCheckmark: false,
              onSelected: (_) => setState(() => _period = p),
              labelStyle: Figma.body(15, color: _period == p ? Colors.white : Figma.ink, weight: FontWeight.w700),
              selectedColor: Figma.lavenderDark,
              backgroundColor: Colors.white,
              side: BorderSide(color: _period == p ? Figma.lavenderDark : Figma.outline),
            ),
        ]),
        // Shown whichever is picked, so the card keeps its height.
        const SizedBox(height: 4),
        Text('A week is 7 days. A season is 3 months.', style: Figma.body(13, color: Figma.inkSoft)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final n in ClearOutGoal.targets)
            ChoiceChip(
              label: Text('$n'),
              selected: _target == n,
              showCheckmark: false,
              onSelected: (_) => setState(() => _target = n),
              labelStyle: Figma.body(15, color: _target == n ? Colors.white : Figma.ink, weight: FontWeight.w700),
              selectedColor: Figma.lavenderDark,
              backgroundColor: Colors.white,
              side: BorderSide(color: _target == n ? Figma.lavenderDark : Figma.outline),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          FilledButton(
            onPressed: () => _answerNudge(nudge, true),
            style: primaryButton(),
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

  static String _things(int n) => n == 1 ? 'thing' : 'things';

  List<Widget> _goalEditor(ClearOutGoal goal, int done) => [
        const SizedBox(height: 10),
        Text('How many things ${goal.periodLabel}?', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          for (final n in ClearOutGoal.targets)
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
            child: Text('Stop this goal', style: Figma.body(14, color: Figma.orangeText, weight: FontWeight.w600)),
          ),
        ]),
      ];

  /// Time-of-day greeting, then "Welcome back", as on `main`. The Sorty
  /// name stays at the top so it's clear which app this is (P6 asked for
  /// clearer branding).
  Widget _header() {
    final name = widget.userData?.name;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const IconBadge(Icons.eco_outlined, size: 36),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text('Sorty', style: Figma.heading(30, color: Figma.lavenderDark, weight: FontWeight.w700)),
          ),
        ),
        if (_uid != null) MessagesButton(me: _uid, chats: widget.chats),
      ]),
      const SizedBox(height: 14),
      Text(greeting, style: Figma.body(15, color: Figma.muted, weight: FontWeight.w600)),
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
    ]);
  }

  /// Shortcuts to the places people go most, as `main`'s pastel 2×2 grid.
  Widget _quickActions() {
    final nav = MainNavigation.navigationKey.currentState;
    Widget tile(IconData icon, String label, String sub, Color bg, Color color, VoidCallback onTap) => Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            // Same action, so screen readers can use it (excludeSemantics drops the child's).
            onTap: onTap,
            child: Material(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(height: 10),
                    Text(label, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(sub, style: Figma.body(13, color: Figma.inkSoft), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ),
            ),
          ),
        );
    return Column(children: [
      Row(children: [
        tile(Icons.map_outlined, 'Map', 'Drop-off spots', Figma.mint, const Color(0xFF4C8059),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen()))),
        const SizedBox(width: 12),
        tile(Icons.checkroom_outlined, 'My clothes', 'All your items', Figma.lilac, Figma.lavenderDark,
            () => nav?.updateIndex(MainNavigationState.closetTab)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        tile(Icons.shopping_bag_outlined, 'My bag', 'Plan a drop-off', Figma.cream, Figma.orangeText, _openBag),
        const SizedBox(width: 12),
        tile(Icons.local_offer_outlined, 'Rewards', 'Points & badges', Figma.sky, const Color(0xFF4376BA),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardsScreen()))),
      ]),
    ]);
  }

  /// The three newest items, like `develop`'s "Recent sorts".
  List<Widget> _recentItems(List<SortRecord> records) {
    final recent = records.where((r) => !r.deleted).toList()
      ..sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
    return [
      Row(children: [
        const Expanded(child: SectionHeading('Recent items')),
        if (recent.isNotEmpty)
          TextButton(
            onPressed: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.closetTab),
            child: Text('See all', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700)),
          ),
      ]),
      if (recent.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: softCardDecoration(),
          child: Text('Nothing sorted yet. Items you sort show up here.', style: Figma.body(15), textAlign: TextAlign.center),
        )
      else
        for (final r in recent.take(3)) _recentTile(r),
      const SizedBox(height: 14),
    ];
  }

  Widget _recentTile(SortRecord r) {
    // No option yet if they said no without a new one, or are deciding later.
    final decision = r.isRejected || r.isLater ? 'Undecided' : r.finalDecision;
    final status = r.isCompleted
        ? 'Done'
        : r.inBag
            ? 'In your bag'
            : r.isKept
                ? 'Keeping it'
                : r.isRejected
                    ? 'To do'
                    : r.isLater
                        ? 'Decide later'
                        : 'Not decided yet';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: softCardDecoration(radius: 16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SortDetailScreen(record: r))),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                SizedBox(width: 52, height: 52, child: GarmentPhoto(url: r.frontUrl, radius: 12)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text([r.title, if (r.brand != null) r.brand!].join(' · '),
                        style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${decision.toUpperCase()} · $status', style: Figma.body(13, color: decisionColor(decision), weight: FontWeight.w700)),
                  ]),
                ),
                if (r.conditionScore > 0) Text('${r.conditionScore}/4', style: Figma.body(14, color: Figma.muted, weight: FontWeight.w600)),
                const Icon(Icons.chevron_right_rounded, color: Figma.ink),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _impactCard(List<SortRecord> records) {
    final impact = ImpactService.completed(records);
    final hangers = ImpactService.hangersFreed(records);
    final none = impact.kgDiverted == 0;
    return TapCard(
      color: Figma.mint,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen())),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.eco_outlined, color: Figma.greenText, size: 22),
          const SizedBox(width: 8),
          Text('Your impact', style: Figma.heading(20)),
        ]),
        const SizedBox(height: 8),
        if (none)
          Text('Your impact shows up here once you drop something off.', style: Figma.body(15, color: Figma.ink))
        else ...[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _stat('${ImpactEstimate.kg(impact.kgDiverted)} kg', 'kept out of landfill'),
            const SizedBox(width: 8),
            _stat('$hangers', hangers == 1 ? 'hanger freed' : 'hangers freed'),
            const SizedBox(width: 8),
            _stat('${ImpactEstimate.kg(impact.co2Kg)} kg', 'CO₂e saved'),
          ]),
          const SizedBox(height: 6),
          Text('Estimates. Tap to see how they’re worked out.', style: Figma.body(12)),
        ],
      ]),
    );
  }

  Widget _stat(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Figma.radiusSmall), boxShadow: softShadow),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: Figma.heading(20, weight: FontWeight.w700))),
            LinesText(label, style: Figma.body(12, color: Figma.ink)),
          ]),
        ),
      );

  Widget _pointsCard() {
    return StreamBuilder<RewardsState>(
      stream: _rewards,
      builder: (context, snapshot) {
        final s = snapshot.data;
        final next = s == null
            ? null
            : RewardsService.rewards.where((r) => r.cost > s.balance).fold<Reward?>(null, (a, r) => a == null || r.cost < a.cost ? r : a);
        return TapCard(
          color: Figma.lilac,
          padding: const EdgeInsets.all(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardsScreen())),
          child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Points & rewards', style: Figma.heading(20)),
                    const SizedBox(height: 4),
                    if (s == null && _rewards != null)
                      const LoadingBlock(label: 'Loading your points', child: Padding(padding: EdgeInsets.symmetric(vertical: 2), child: Skeleton(height: 16, width: 200, color: Colors.white)))
                    else
                      Text(
                        s == null ? 'Earn points by dropping things off.' : '${s.balance} points · ${s.badgesEarned} badge${s.badgesEarned == 1 ? '' : 's'} · ${s.goalsCompleted} goal${s.goalsCompleted == 1 ? '' : 's'} done',
                        style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600),
                      ),
                    Text(RewardsService.pointsHelp, style: Figma.body(12, color: Figma.ink)),
                    if (next != null)
                      Text('${next.cost - s!.balance} more for ${next.title.toLowerCase()} at ${next.store}', style: Figma.body(13, color: Figma.ink)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.local_offer_outlined, size: 28, color: Figma.lavenderDark),
                ),
              ]),
        );
      },
    );
  }

  Widget _eventCard(DemoEvent e) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.card(Figma.sky, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF4376BA), size: 22),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Text('Sample', style: Figma.body(12, color: const Color(0xFF4376BA), weight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(e.title, style: Figma.heading(20)),
        const SizedBox(height: 4),
        Text('${shortDate(e.start)}, ${shortTime(e.start)}–${shortTime(e.end)}', style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600)),
        Text(e.place, style: Figma.body(13)),
        const SizedBox(height: 4),
        Text(e.details, style: Figma.body(13)),
        const SizedBox(height: 10),
        _interested
            ? Text('See you there! It’s in your calendar.', style: Figma.body(14, color: Figma.greenText, weight: FontWeight.w600))
            : FilledButton.icon(
                onPressed: () => _interestedIn(e),
                icon: const Icon(Icons.event_available_outlined, size: 18),
                label: Text('I’m interested', style: Figma.body(15, color: Colors.white, weight: FontWeight.w700)),
                style: primaryButton(),
              ),
      ]),
    );
  }
}

/// The page's main action, as `main`'s purple "Ready to sort" banner.
class _SortHero extends StatelessWidget {
  const _SortHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: Figma.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Figma.lavenderDark.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Stack(children: [
        Positioned(
          right: -24,
          top: -24,
          child: ExcludeSemantics(child: Icon(Icons.checkroom, size: 130, color: Colors.white.withValues(alpha: 0.1))),
        ),
        Padding(
          padding: const EdgeInsets.all(22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.checkroom, color: Colors.white, size: 26),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: Text('Give it a second life', style: Figma.body(13, color: Colors.white, weight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 18),
            Text('Ready to sort your clothes?', style: Figma.heading(28, color: Colors.white, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Tell us about an item you’re done with, and we’ll suggest what you can do with it.',
                style: Figma.body(15, color: Colors.white, weight: FontWeight.w500)),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.sortTab),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Figma.lavenderDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.photo_camera_outlined, size: 22),
                label: Text('Sort my clothes!', style: Figma.body(17, color: Figma.lavenderDark, weight: FontWeight.w700)),
              ),
            ),
          ]),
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
    return TapCard(
      color: color,
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Figma.heading(22)),
            const SizedBox(height: 6),
            Text(body, style: Figma.body(14, color: Figma.ink)),
          ]),
        ),
        const SizedBox(width: 12),
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), shape: BoxShape.circle),
          child: Icon(icon, size: 28, color: Figma.ink),
        ),
      ]),
      onTap: onTap,
    );
  }
}

/// Practical care and repair tips, one at a time, like `develop`'s
/// "Did you know?" banner. These are everyday advice, not statistics, so they
/// don't need a source. Tap for another.
const List<String> careTips = [
  'Wash clothes in cold water and air-dry them when you can. It’s gentler on the fabric.',
  'A fabric shaver removes pilling in a few minutes.',
  'Sew a loose button back on as soon as you notice it, before it falls off.',
  'Wash dark jeans inside out to help keep their colour.',
  'Fold heavy knits instead of hanging them, so they keep their shape.',
  'Not sure about an item? Ask yourself if you’d buy it again today.',
  'Before you donate, wash items and check the pockets.',
];

class _TipBanner extends StatefulWidget {
  const _TipBanner();
  @override
  State<_TipBanner> createState() => _TipBannerState();
}

class _TipBannerState extends State<_TipBanner> {
  late int _i = DateTime.now().day % careTips.length;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Quick tip: ${careTips[_i]} Tap for another tip.',
      excludeSemantics: true,
      // Same action, so screen readers can use it (excludeSemantics drops the child's).
      onTap: () => setState(() => _i = (_i + 1) % careTips.length),
      child: GestureDetector(
        onTap: () => setState(() => _i = (_i + 1) % careTips.length),
        // `main`'s dark "Did you know?" banner, with the button on the right.
        child: Container(
          width: double.infinity,
          height: 132,
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF231C2E), Color(0xFF2E2742)]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Quick tip', style: Figma.body(15, color: Colors.white, weight: FontWeight.w700)),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(careTips[_i], key: ValueKey(_i), maxLines: 3, overflow: TextOverflow.ellipsis,
                          style: Figma.body(16, color: Colors.white, weight: FontWeight.w500)),
                    ),
                  ),
                ),
                Text('Tap for another tip', style: Figma.body(12, color: const Color(0xFFD9D3E3))),
              ]),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.tips_and_updates_outlined, color: Colors.white, size: 28),
            ),
          ]),
        ),
      ),
    );
  }
}
