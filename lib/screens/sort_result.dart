import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/share_screen.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/services/sort_gateway.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/local_photo.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/widgets/reject_reason_sheet.dart';

/// Result (Figma: "You did it!"). Pops with `true` once the participant has
/// accepted or rejected, so the Sort screen can reset.
class SortResultScreen extends StatefulWidget {
  const SortResultScreen({super.key, required this.sortData, this.photo, this.session, this.gateway = const SortGateway()});
  final SortData sortData;
  final XFile? photo;
  /// Shared with the Sort screen so a rescan updates the same record.
  final SortSession? session;
  final SortGateway gateway;

  @override
  State<SortResultScreen> createState() => _SortResultScreenState();
}

class _SortResultScreenState extends State<SortResultScreen> {
  bool _accepted = false;
  bool _completed = false;
  String? _wishlistChoice; // 'offer' or 'dropoff'
  String? _hub;
  /// Set when the item was offered straight to one organization.
  String? _offeredTo;
  late final SortSession _session = widget.session ?? SortSession(widget.sortData.sid);
  /// Set when saving the item (or its photos) didn't work.
  SaveResult _itemSave = SaveResult.saved;
  /// The latest choice, kept so it can be saved again.
  ({String status, Map<String, dynamic> extra})? _lastOutcome;
  bool _choiceUnsaved = false;
  bool _retrying = false;
  bool _rejecting = false;
  late ScaffoldMessengerState _messenger;
  /// The option the participant picks; starts on Sorty's recommendation.
  late String _choice = widget.sortData.decision;

  SortData get _sort => widget.sortData;

  static const _options = ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep'];

  bool get _keeping => _choice == 'Keep';

  Map<String, dynamic> get _choiceFields => {
        'chosenDecision': _choice,
        'followedRecommendation': _choice == _sort.decision,
      };

  @override
  void initState() {
    super.initState();
    // Saved straight away with status 'suggested'; accept / reject update it.
    Future.microtask(_saveItem);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  /// Tell them even if they've already left this screen.
  void _warnAfterLeaving() => _messenger.showSnackBar(
        const SnackBar(content: Text('We couldn’t confirm your last sort was saved. Check it in My clothes.')),
      );

  Future<void> _saveItem() async {
    final firstSave = !_session.created;
    _session.created = true;
    final result = await widget.gateway.saveSort(_sort, firstSave: firstSave);
    if (result == SaveResult.failed && firstSave) _session.created = false;
    if (!mounted) {
      if (result != SaveResult.saved) _warnAfterLeaving();
      return;
    }
    setState(() => _itemSave = result);
  }

  Future<bool> _saveChoice(String status, Map<String, dynamic> extra) async {
    final outcome = (status: status, extra: extra);
    _lastOutcome = outcome;
    final ok = await widget.gateway.recordOutcome(_sort.sid, status, extra);
    // A newer choice decides what's shown.
    if (_lastOutcome != outcome) return ok;
    if (!mounted) {
      if (!ok) _warnAfterLeaving();
      return ok;
    }
    setState(() => _choiceUnsaved = !ok);
    return ok;
  }

  /// Saves the item first if needed, so the choice has a record to go on.
  Future<void> _retry() async {
    setState(() => _retrying = true);
    final itemHadFailed = _itemSave == SaveResult.failed;
    if (itemHadFailed) {
      await _saveItem();
    } else if (_itemSave == SaveResult.photosMissing) {
      final result = await widget.gateway.retryPhotos(_sort);
      if (mounted) setState(() => _itemSave = result);
    }
    final last = _lastOutcome;
    var choiceSaved = false;
    // A choice that already saved is only sent again if the item itself had
    // failed, so retrying photos never moves the time of a choice.
    if (mounted && last != null && _itemSave != SaveResult.failed && (_choiceUnsaved || itemHadFailed)) {
      choiceSaved = await _saveChoice(last.status, last.extra);
    }
    if (!mounted) return;
    setState(() => _retrying = false);
    if (choiceSaved && last!.status == 'rejected') _finishReject();
  }

  Color get _decisionColor => _colorFor(_sort.decision);

  static Color _colorFor(String decision) {
    switch (decision) {
      case 'Resell': return const Color(0xFF5E9E6E);
      case 'Donate': return const Color(0xFF4F7FC0);
      case 'Recycle': return const Color(0xFFB98A1E);
      case 'Repair': return const Color(0xFFC0602E);
      case 'Keep': return const Color(0xFF7A5BA6);
      default: return Figma.ink;
    }
  }

  Future<void> _accept() async {
    setState(() => _accepted = true);
    // Keep & wear it: nothing to drop off, so it skips the bag and earns no impact.
    _saveChoice(_keeping ? 'kept' : 'accepted', _choiceFields);
  }

  /// Impact only counts once the participant confirms the item left the house.
  Future<void> _complete() async {
    setState(() => _completed = true);
    _saveChoice('completed', {'completedVia': 'self-report'});
  }

  Future<void> _reject() async {
    final feedback = await showRejectReasonSheet(context);
    if (feedback == null || !mounted) return;
    // Only say it saved, and leave, once it really has.
    setState(() => _rejecting = true);
    final ok = await _saveChoice('rejected', feedback.toMap());
    if (!mounted) return;
    setState(() => _rejecting = false);
    if (ok) _finishReject();
  }

  void _finishReject() {
    _messenger.showSnackBar(const SnackBar(content: Text('Thanks, your feedback was saved.')));
    Navigator.pop(context, true);
  }

  void _backHome() {
    Navigator.pop(context, true);
    MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.homeTab);
  }

  Widget _saveBanner() {
    final message = _itemSave == SaveResult.failed
        ? 'We couldn’t confirm this sort was saved. Check your connection.'
        : _choiceUnsaved
            ? 'We couldn’t confirm your choice was saved. Check your connection.'
            : 'Your sort saved, but a photo didn’t upload.';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: Figma.card(Figma.peach, radius: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(message, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _retrying ? null : _retry,
          style: FilledButton.styleFrom(backgroundColor: Figma.ink),
          child: Text(_retrying ? 'Retrying…' : 'Retry', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Future<void> _offerToWishlist(List<WishlistEntry> matches) async {
    final hub = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Where do you want to drop it?', style: Figma.heading(22)),
            const SizedBox(height: 4),
            Text('Leave it at a partner hub. No need to meet anyone.', style: Figma.body(14)),
            const SizedBox(height: 12),
            for (final h in demoHubs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.storefront_outlined, color: Figma.ink),
                title: Text(h, style: Figma.body(15, color: Figma.ink)),
                onTap: () => Navigator.pop(ctx, h),
              ),
          ]),
        ),
      ),
    );
    if (hub == null || !mounted) return;
    setState(() {
      _wishlistChoice = 'offer';
      _hub = hub;
      _accepted = true;
    });
    _saveChoice('accepted', {
      ..._choiceFields,
      'wishlistChoice': 'offer',
      'offeredTo': matches.map((m) => m.who).toList(),
      'handoverHub': hub,
      'listed': true,
      'listedAt': DateTime.now(),
    });
  }

  /// Reserve the item for one organization and take it to them yourself.
  void _offerDirect(WishlistEntry org) {
    final place = orgLocation(org.who);
    setState(() {
      _wishlistChoice = 'offer';
      _offeredTo = org.who;
      _hub = org.who;
      _accepted = true;
    });
    _saveChoice('accepted', {
      ..._choiceFields,
      'wishlistChoice': 'offer',
      'offeredTo': [org.who],
      'offeredDirect': true,
      'handoverHub': org.who,
      if (place != null) 'handoverAddress': place.address,
    });
  }

  void _directions(String who) {
    final place = orgLocation(who);
    if (place == null) return;
    launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '${place.position.latitude},${place.position.longitude}'}),
      mode: LaunchMode.externalApplication,
    );
  }

  void _usualDropOff() {
    setState(() => _wishlistChoice = 'dropoff');
    _saveChoice(_accepted ? 'accepted' : 'suggested', {'wishlistChoice': 'dropoff'});
    Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(decision: _choice)));
  }

  @override
  Widget build(BuildContext context) {
    final matches = _keeping ? const <WishlistEntry>[] : matchWishlists(_sort.itemType, _choice);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _accepted);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Figma.ink, size: 32),
            onPressed: () => Navigator.pop(context, _accepted),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            children: [
              Text('Your result', style: Figma.heading(30)),
              const SizedBox(height: 20),
              if (_itemSave != SaveResult.saved || _choiceUnsaved) _saveBanner(),
              _summary(),
              if (_sort.reason.isNotEmpty) ...[
                const SizedBox(height: 8),
                _reasonCard(),
              ],
              const SizedBox(height: 8),
              Text(
                'Sorty doesn’t assess your photos yet. This advice comes from the brand and damage you enter.',
                style: Figma.body(13),
              ),
              const SizedBox(height: 20),
              _optionsList(),
              if (matches.isNotEmpty) ...[
                const SizedBox(height: 20),
                _wishlistCard(matches),
              ],
              const SizedBox(height: 20),
              _bigButton(
                _accepted ? (_keeping ? 'KEEPING IT ✓' : 'ACCEPTED ✓') : _keeping ? 'KEEP & WEAR IT' : 'ACCEPT: ${_choice.toUpperCase()}',
                Figma.lavender,
                _accepted || _rejecting ? null : _accept,
              ),
              if (_accepted) ...[
                const SizedBox(height: 12),
                _keeping ? _keepNote() : _impactNote(),
              ],
              if (!_keeping) ...[
                const SizedBox(height: 16),
                _mapCard(),
              ],
              const SizedBox(height: 16),
              _shareRow(),
              const SizedBox(height: 16),
              if (_accepted) ...[
                _bigButton('SORT ANOTHER ITEM', Figma.lavender, () => Navigator.pop(context, true)),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _backHome,
                  icon: const Icon(Icons.home_outlined, size: 20),
                  label: Text('Back to Home', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(foregroundColor: Figma.ink, minimumSize: const Size.fromHeight(48)),
                ),
              ] else
                _bigButton(_rejecting ? 'SAVING…' : 'REJECT', Figma.orange, _rejecting ? null : _reject),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary() {
    final score = _sort.conditionScore;
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Container(
        width: 130,
        height: 130,
        decoration: BoxDecoration(
          color: Figma.pink,
          borderRadius: BorderRadius.circular(18),
          image: widget.photo != null ? DecorationImage(image: localPhoto(widget.photo!), fit: BoxFit.cover) : null,
        ),
        child: widget.photo == null ? const Icon(Icons.image_outlined, size: 64, color: Figma.ink) : null,
      ),
      const SizedBox(width: 18),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_sort.itemType ?? 'Your item', style: Figma.heading(24)),
          const SizedBox(height: 8),
          Semantics(
            label: 'Condition score $score out of 4',
            // The words wrap under the stars on narrow phones.
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(4, (i) => Icon(i < score ? Icons.star_rounded : Icons.star_outline_rounded, size: 20, color: Figma.orange)),
              ),
              Text('$score out of 4 · ${DecisionService.conditionLabel(score)}', style: Figma.body(14)),
            ]),
          ),
          const SizedBox(height: 8),
          Text('Sorty says', style: Figma.body(12, color: Figma.muted)),
          Text(
            _sort.resaleEstimate > 0 ? '${_sort.decision}: ~\$${_sort.resaleEstimate}' : _sort.decision,
            style: Figma.heading(26, color: _decisionColor, weight: FontWeight.w700),
          ),
          if (_sort.resaleHigh > 0)
            Text('Likely \$${_sort.resaleLow}–\$${_sort.resaleHigh}', style: Figma.body(13, color: Figma.muted)),
        ]),
      ),
    ]);
  }

  Widget _reasonCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: Figma.card(Figma.cream, radius: 14),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: 'Why? ', style: Figma.body(18, color: Figma.ink, weight: FontWeight.w700)),
          TextSpan(text: _sort.reason, style: Figma.body(18, color: Figma.ink)),
        ]),
      ),
    );
  }

  Widget _keepNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: Figma.card(Figma.cream, radius: 14),
      child: Text(
        'It’s back in your closet. Wearing clothes for longer is one of the simplest ways to cut fashion waste. '
        'We don’t count it as impact, since nothing left the house.',
        style: Figma.body(15, color: Figma.ink),
      ),
    );
  }

  Widget _impactNote() {
    final i = ImpactService.forItem(_sort.itemType, _choice);
    final kg = ImpactEstimate.kg(i.kgDiverted);
    final what = ImpactService.keepsInUse(_choice)
        ? 'about $kg kg of clothing kept in use, saving about ${ImpactEstimate.kg(i.co2Kg)} kg CO₂e '
            'and ${ImpactEstimate.litres(i.waterLitres)} L of water'
        : 'about $kg kg of clothing kept out of landfill';
    final done = ImpactService.doneLabel(_choice, offered: _wishlistChoice == 'offer');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: Figma.card(Figma.cream, radius: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          _completed ? 'Added to your impact: $what.' : 'Once it’s done, this adds $what to your impact.',
          style: Figma.body(15, color: Figma.ink),
        ),
        const SizedBox(height: 4),
        Text(ImpactService.estimateNote(_choice), style: Figma.body(12, color: Figma.inkSoft)),
        const SizedBox(height: 10),
        if (_completed)
          Text('Done ✓', style: Figma.body(15, color: const Color(0xFF5E9E6E), weight: FontWeight.w700))
        else ...[
          Text('Not yet? It’s waiting in your clear-out bag, where you can plan one trip for everything.', style: Figma.body(13)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClearOutBagScreen())),
              style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark),
              child: Text('Open my clear-out bag', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            ),
            OutlinedButton(
              onPressed: _complete,
              style: OutlinedButton.styleFrom(foregroundColor: Figma.ink),
              child: Text(done, style: Figma.body(15, color: Figma.ink)),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _optionsList() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Your options', style: Figma.heading(21)),
      const SizedBox(height: 2),
      Text(_accepted ? 'You chose $_choice.' : 'Go with our pick, or choose another.', style: Figma.body(13, color: Figma.muted)),
      const SizedBox(height: 10),
      for (final o in _options) _optionTile(o),
    ]);
  }

  Widget _optionTile(String option) {
    final selected = _choice == option;
    final recommended = option == _sort.decision;
    final color = _colorFor(option);
    final i = ImpactService.forItem(_sort.itemType, option);
    final (icon, desc) = switch (option) {
      'Resell' => (Icons.sell_outlined, _sort.resaleHigh > 0
          ? 'Sell it online or at a consignment store for about \$${_sort.resaleEstimate}.'
          : 'Sell it online or at a consignment store.'),
      'Keep' => (Icons.checkroom_outlined, 'Not ready to let go? Keep wearing it.'),
      'Donate' => (Icons.volunteer_activism_outlined, 'Give it to a thrift store or charity.'),
      'Recycle' => (Icons.recycling, 'Drop it at a textile recycling bin.'),
      _ => (
          Icons.build_outlined,
          'Fix it with a tailor or repair café and keep wearing it. A repair café is a community meet-up where '
              'volunteers help you fix things. For pilling, a fabric shaver (a small tool that trims off the bobbles) can help.',
        ),
    };
    final impact = option == 'Keep'
        ? 'Stays in your closet, no drop-off needed'
        : ImpactService.keepsInUse(option)
            ? '≈ ${ImpactEstimate.kg(i.co2Kg)} kg CO₂e saved'
            : '≈ ${ImpactEstimate.kg(i.kgDiverted)} kg kept out of landfill';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        button: true,
        label: '$option${recommended ? ', recommended' : ''}',
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _accepted ? null : () => setState(() => _choice = option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? Figma.pink : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? Figma.lavenderDark : const Color(0xFFE2DDE6), width: selected ? 2 : 1),
            ),
            child: Row(children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(option, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700)),
                    if (recommended) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: Figma.card(Figma.lavender, radius: 10),
                        child: Text('Recommended', style: Figma.body(11, color: Figma.ink, weight: FontWeight.w600)),
                      ),
                    ],
                  ]),
                  Text(desc, style: Figma.body(13)),
                  Text(impact, style: Figma.body(12, color: Figma.muted)),
                ]),
              ),
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? Figma.lavenderDark : Figma.muted),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _wishlistCard(List<WishlistEntry> matches) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Figma.lavender, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.favorite_rounded, color: Figma.lavenderDark, size: 20),
          const SizedBox(width: 6),
          Expanded(child: Text(wantedLabel(matches.length), style: Figma.heading(19))),
        ]),
        Text('Matched by item type only. Material, condition and size aren’t checked.', style: Figma.body(12, color: Figma.inkSoft)),
        const SizedBox(height: 10),
        for (final m in matches)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.who, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
                  Text(m.wants, style: Figma.body(13)),
                ]),
              ),
              if (_wishlistChoice != 'offer' && orgLocation(m.who) != null)
                OutlinedButton(
                  onPressed: () => _offerDirect(m),
                  style: OutlinedButton.styleFrom(foregroundColor: Figma.ink, side: const BorderSide(color: Figma.lavenderDark)),
                  child: Text('Offer', style: Figma.body(14, color: Figma.ink, weight: FontWeight.w600)),
                ),
            ]),
          ),
        const SizedBox(height: 6),
        if (_offeredTo != null) ...[
          Text('Reserved for $_offeredTo! Take it to: ${orgLocation(_offeredTo!)?.address ?? _offeredTo}',
              style: Figma.body(14, color: const Color(0xFF5E9E6E), weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('It’s in your clear-out bag as its own stop. Check in there with their code.', style: Figma.body(13)),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _directions(_offeredTo!),
            icon: const Icon(Icons.directions, size: 18),
            label: Text('Get directions', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark),
          ),
        ] else if (_wishlistChoice == 'offer')
          Text('Reserved! Drop it at: $_hub', style: Figma.body(14, color: const Color(0xFF5E9E6E), weight: FontWeight.w600))
        else
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(
              onPressed: () => _offerToWishlist(matches),
              style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark, foregroundColor: Colors.white),
              child: Text('Leave it at a hub', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            ),
            OutlinedButton(
              onPressed: _usualDropOff,
              style: OutlinedButton.styleFrom(foregroundColor: Figma.ink),
              child: Text('Use the usual drop-off', style: Figma.body(15, color: Figma.ink)),
            ),
          ]),
      ]),
    );
  }

  Widget _bigButton(String label, Color color, VoidCallback? onTap) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color.withValues(alpha: 0.6),
          foregroundColor: Figma.ink,
          disabledForegroundColor: Figma.ink,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(label, style: Figma.heading(22, weight: FontWeight.w600)),
      ),
    );
  }

  Widget _mapCard() {
    return Material(
      color: Figma.pink,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(decision: _choice))),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          child: Column(children: [
            Text('See where you can take your clothes', style: Figma.body(15, color: Figma.ink), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Icon(Icons.map_outlined, size: 40, color: Figma.ink),
          ]),
        ),
      ),
    );
  }

  Widget _shareRow() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ShareScreen(photo: widget.photo, decision: _choice, itemType: _sort.itemType)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          const Icon(Icons.camera_alt_outlined, size: 30, color: Figma.ink),
          const SizedBox(width: 6),
          const Icon(Icons.facebook, size: 30, color: Figma.ink),
          const SizedBox(width: 12),
          Text('share on your socials', style: Figma.body(16, color: Figma.ink)),
        ]),
      ),
    );
  }
}
