import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/welcome/tutorial.dart';
import 'package:sorty/services/everyday_impact.dart';
import 'package:sorty/widgets/closet_scene.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/data/prompts.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/chat.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/rewards_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/claim_service.dart';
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

  /// Demo only: how many times "Next prompt" was tapped, to show the others.
  int _promptShift = 0;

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
            final asked = records.where((r) => r.onBoard && !r.isClaimed && r.pendingRequests.isNotEmpty).toList();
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
                        // 1. One next step: whatever needs them most.
                        ..._nextStep(records, bag, asked, claimed),
                        // A spark (a reason) or a facilitator (it's easy), one a day.
                        _promptCard(promptFor(
                          bagHasItems: bag.isNotEmpty,
                          bagShown: false,
                          day: DateTime.now().add(Duration(days: _promptShift)),
                        )),
                        const SizedBox(height: 14),
                        // 2. The main action.
                        const _SortHero(),
                        const SizedBox(height: 14),
                        // The clear-out bag, right after Find a swap.
                        _ActionCard(
                          color: Figma.goldSoft,
                          title: 'Your clear-out bag',
                          body: bag.isEmpty
                              ? 'Empty for now. Things you decide to let go of land here.'
                              : '${bag.length} item${bag.length == 1 ? '' : 's'} ready to go. Plan one trip for all of them.',
                          icon: Icons.shopping_bag_outlined,
                          onTap: _openBag,
                        ),
                        const SizedBox(height: 14),
                        // 3. How it's going, in one card.
                        const SectionHeading('Your progress'),
                        _progressCard(records),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const ClosetScene(),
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
            Skeleton(height: 270, radius: 24, color: Figma.forest.withValues(alpha: 0.18)),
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
        color: Figma.gold,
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
                child: const Icon(Icons.notifications_active_outlined, color: Figma.goldText, size: 24),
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

  /// The single most urgent thing, in order: someone wants to swap, a swap to
  /// drop off, today's (or a missed) drop-off day, then the clear-out goal or
  /// nudge. The bag has its own card under the Sort and swap card. Anything else waiting is counted underneath.
  List<Widget> _nextStep(List<SortRecord> records, List<SortRecord> bag, List<SortRecord> asked, List<SortRecord> claimed) {
    String itemName(SortRecord r) => r.name ?? r.itemType?.toLowerCase() ?? 'item';
    void open(SortRecord r) => Navigator.push(context, MaterialPageRoute(builder: (_) => SortDetailScreen(record: r)));
    final steps = <Widget>[
      for (final r in asked)
        _ActionCard(
          color: Figma.limeSoft,
          title: r.pendingRequests.length == 1
              ? 'Someone wants to swap for your ${itemName(r)}'
              : '${r.pendingRequests.length} people want to swap for your ${itemName(r)}',
          body: 'See who asked and say yes or no thanks.',
          icon: Icons.swap_horiz_rounded,
          onTap: () => open(r),
        ),
      for (final r in claimed)
        _ActionCard(
          color: Figma.sky,
          title: 'You agreed to swap your ${itemName(r)}',
          body: 'Leave it at ${r.claimHub ?? 'a partner hub'}${r.claimExpiresAt == null ? '' : ' by ${shortDate(r.claimExpiresAt!)}'}. Tap for the code.',
          icon: Icons.handshake_outlined,
          onTap: () => open(r),
        ),
      ..._reminder(bag).take(1),
    ];
    final more = steps.length - 1;
    return [
      if (steps.isNotEmpty) steps.first else if (!_nudgeOff) _goalOrNudge(records),
      if (more > 0)
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text('+ $more more waiting for you in Closet', style: Figma.body(13, color: Figma.inkSoft, weight: FontWeight.w600)),
        ),
      if (steps.isNotEmpty || !_nudgeOff) const SizedBox(height: 14),
    ];
  }

  Widget _promptCard(BehaviourPrompt p) {
    final spark = p.kind == PromptKind.spark;
    void go() => switch (p.action) {
          PromptAction.sort => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.sortTab),
          PromptAction.bag => _openBag(),
          PromptAction.swaps => () {
              CommunityScreen.openSwaps.value = true;
              MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.communityTab);
            }(),
        };
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        decoration: BoxDecoration(
          color: spark ? Figma.pinkSoft : Figma.sky,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Just for showing the prompts in a demo; take out before the study.
          Padding(
            padding: const EdgeInsets.only(left: 32, bottom: 4),
            child: Text('Demo notification', style: Figma.body(12, color: Figma.inkSoft, weight: FontWeight.w700)),
          ),
          Row(children: [
            Icon(spark ? Icons.auto_awesome_rounded : Icons.bolt_rounded, color: spark ? Figma.pinkText : Figma.skyText, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(p.text, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600))),
            const SizedBox(width: 6),
            TextButton(
              onPressed: go,
              style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
              child: Text(p.actionLabel, style: Figma.body(14, color: Figma.forest, weight: FontWeight.w800)),
            ),
          ]),
          // Just for showing the prompts in a demo; take out before the study.
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                child: Text(spark ? 'Spark' : 'Facilitator', style: Figma.body(12, color: Figma.ink, weight: FontWeight.w700)),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _promptShift++),
                style: TextButton.styleFrom(minimumSize: const Size(48, 40), padding: const EdgeInsets.symmetric(horizontal: 8)),
                icon: const Icon(Icons.refresh_rounded, size: 18, color: Figma.inkSoft),
                label: Text('Next prompt (just for demo)', style: Figma.body(12, color: Figma.inkSoft, weight: FontWeight.w700)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  /// Impact, points and the current goal in one card. Tap for the full impact page.
  Widget _progressCard(List<SortRecord> records) {
    final e = EverydayImpact(records);
    final goal = _goal;
    final goalDone = goal != null && goal.isActive ? RewardsService.checkInsBetween(records, goal.startedAt) : null;
    return TapCard(
      color: Figma.mint,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen())),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(e.finished == 0 ? 'Nothing finished yet' : e.headline, style: Figma.heading(18, weight: FontWeight.w700))),
          const Icon(Icons.chevron_right_rounded, color: Figma.ink),
        ]),
        const SizedBox(height: 8),
        StreamBuilder<RewardsState>(
          stream: _rewards,
          builder: (context, snap) => Text(
            [
              '${EverydayImpact.plural(e.secondLives, 'piece')} reused',
              if (snap.data != null) '${snap.data!.balance} points',
              if (goal != null && goal.isActive && goalDone != null) 'goal ${goalDone.clamp(0, goal.target)} of ${goal.target}',
            ].join(' · '),
            style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: e.progress,
            minHeight: 8,
            backgroundColor: Colors.white,
            valueColor: const AlwaysStoppedAnimation(Figma.forest),
          ),
        ),
        const SizedBox(height: 4),
        Text(e.milestoneText, style: Figma.body(12, color: Figma.inkSoft)),
      ]),
    );
  }

  /// How often they asked to be nudged (onboarding step 3, or Settings).
  String? get _frequency => widget.userData?.nudgeFrequency;

  /// Reminders are off and there's no goal running: no prompt at all.
  bool get _nudgeOff => _frequency == NudgeFrequency.off && !(_goal?.isActive ?? false);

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
            IconBadge(reached ? Icons.emoji_events : Icons.flag_outlined, color: Figma.goldText, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                reached
                    ? 'Goal reached! 🎉 +${RewardsService.goalPoints(goal.target)} points'
                    : goal.isSeason
                        ? 'This season’s clear-out'
                        : 'This week’s clear-out',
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
              color: Figma.forest,
              backgroundColor: Figma.limeSoft,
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
    if (goal != null && goal.hidesNudgeFor(_frequency) && !_reopenNudge) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: Figma.surface(Figma.limeSoft, radius: 18),
        child: Row(children: [
          Expanded(child: Text('No clear-out goal right now. Change your mind?', style: Figma.body(15, color: Figma.ink))),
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
      decoration: Figma.surface(Figma.limeSoft, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.wb_sunny_outlined, color: Figma.forest, size: 22),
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
              labelStyle: Figma.body(15, color: Figma.ink, weight: FontWeight.w700),
              selectedColor: Figma.lime,
              backgroundColor: Colors.white,
              side: Figma.chipSide(_period == p),
            ),
        ]),
        // Shown whichever is picked, so the card keeps its height.
        const SizedBox(height: 4),
        Text('A week is 7 days. A season is 3 months.', style: Figma.body(13, color: Figma.inkSoft)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final n in ClearOutGoal.targets)
            ChoiceChip(
              label: Text('$n · +${RewardsService.goalPoints(n)} pts'),
              selected: _target == n,
              showCheckmark: false,
              onSelected: (_) => setState(() => _target = n),
              labelStyle: Figma.body(15, color: Figma.ink, weight: FontWeight.w700),
              selectedColor: Figma.lime,
              backgroundColor: Colors.white,
              side: Figma.chipSide(_target == n),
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
              label: Text('$n · +${RewardsService.goalPoints(n)}'),
              selected: goal.target == n,
              showCheckmark: false,
              // Can't drop the goal to what's already done and claim the bonus.
              onSelected: n == goal.target || n <= done ? null : (_) => _changeGoal(goal, target: n),
              labelStyle: Figma.body(14, color: n <= done && n != goal.target ? Figma.muted : Figma.ink),
              selectedColor: Figma.lime,
              backgroundColor: Colors.white,
              side: Figma.chipSide(goal.target == n),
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
            child: Text('Stop this goal', style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600)),
          ),
        ]),
      ];

  /// A small pill in the header with the current balance. Tap to see where
  /// the points came from.
  Widget _pointsButton() => StreamBuilder<RewardsState>(
        stream: _rewards,
        builder: (context, snap) {
          final balance = snap.data?.balance;
          return Semantics(
            button: true,
            label: balance == null ? 'Points' : '$balance points',
            excludeSemantics: true,
            child: Material(
              color: Figma.lime,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => _showPoints(snap.data),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.stars_rounded, size: 20, color: Figma.forest),
                    const SizedBox(width: 4),
                    Text(balance == null ? 'Points' : '$balance', style: Figma.body(15, color: Figma.forest, weight: FontWeight.w800)),
                  ]),
                ),
              ),
            ),
          );
        },
      );

  void _showPoints(RewardsState? r) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Figma.page,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your points', style: Figma.heading(24, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${r?.balance ?? 0}', style: Figma.heading(44, color: Figma.forest, weight: FontWeight.w800)),
            const SizedBox(height: 12),
            _pointsRow('From drop-off check-ins', r?.itemPointsTotal ?? 0),
            _pointsRow('Goal bonuses', r?.goalPointsTotal ?? 0),
            if ((r?.spent ?? 0) > 0) _pointsRow('Spent on rewards', -(r!.spent)),
            const SizedBox(height: 8),
            Text('Earn points by scanning the QR code where you drop items off.', style: Figma.body(14, color: Figma.inkSoft)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardsScreen()));
                },
                style: primaryButton(),
                child: Text('See rewards', style: Figma.body(17, color: Colors.white, weight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _pointsRow(String label, int points) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: Figma.body(15, color: Figma.ink))),
          Text(points < 0 ? '−${-points}' : '+$points', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
        ]),
      );

  /// Time-of-day greeting, then "Welcome back", as on `main`. The Sorty
  /// name stays at the top so it's clear which app this is (P6 asked for
  /// clearer branding).
  Widget _header() {
    final name = widget.userData?.name;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const IconBadge(Icons.eco_outlined, size: 36),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text('Sorty', style: Figma.heading(30, color: Figma.forest, weight: FontWeight.w700)),
          ),
        ),
        if (_uid != null) _pointsButton(),
        IconButton(
          tooltip: 'How Sorty works',
          onPressed: () => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
            fullscreenDialog: true,
            builder: (ctx) => TutorialScreen(firstTime: false, onDone: (_) => Navigator.of(ctx).pop()),
          )),
          icon: const Icon(Icons.help_outline_rounded, color: Figma.forest, size: 26),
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
        boxShadow: Figma.lift,
      ),
      // The site's mission card: forest green with a pink circle peeking
      // over the top-right corner.
      child: Stack(children: [
        const CornerBlob(size: 120),
        Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const StatusPill('Clear out · Swap in'),
            const SizedBox(height: 18),
            // Kept clear of the pink circle, so white text never sits on pink.
            Padding(
              padding: const EdgeInsets.only(right: 56),
              child: Text('Clear out, swap in', style: Figma.heading(28, color: Colors.white, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 6),
            Text('Sort what you’re done with, and find new-to-you pieces from other people on Sorty.',
                style: Figma.body(15, color: Colors.white, weight: FontWeight.w500)),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.sortTab),
                // The site's `.button.light`: cream with ink text.
                style: FilledButton.styleFrom(
                  backgroundColor: Figma.page,
                  foregroundColor: Figma.ink,
                  shape: Figma.pill,
                ),
                icon: const Icon(Icons.photo_camera_outlined, size: 22),
                label: Text('Sort my clothes!', style: Figma.body(17, color: Figma.ink, weight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  CommunityScreen.openSwaps.value = true;
                  MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.communityTab);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 1.5),
                  shape: Figma.pill,
                ),
                icon: const Icon(Icons.swap_horiz_rounded, size: 22),
                label: Text('Find a swap', style: Figma.body(17, color: Colors.white, weight: FontWeight.w800)),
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
