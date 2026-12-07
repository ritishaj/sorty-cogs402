import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/screens/clear_out_bag.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/share_screen.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/widgets/celebration.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/services/location_service.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/services/sort_gateway.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/local_photo.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/widgets/reject_reason_sheet.dart';
import 'package:sorty/widgets/soft_ui.dart';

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
  /// Whether it was already accepted before the offer, so withdrawing goes back.
  bool _acceptedBeforeOffer = false;
  /// Posted to Swaps from here instead of accepting or rejecting.
  bool _swapListed = false;
  late final SortSession _session = widget.session ?? SortSession(widget.sortData.sid);
  /// Set when saving the item (or its photos) didn't work.
  SaveResult _itemSave = SaveResult.saved;
  /// The latest choice, kept so it can be saved again.
  ({String status, Map<String, dynamic> extra})? _lastOutcome;
  bool _choiceUnsaved = false;
  bool _retrying = false;
  bool _rejecting = false;
  /// For "Keep": kept as a keepsake rather than to wear.
  bool _keepsake = false;
  /// "Decide later" was tapped.
  bool _deferred = false;
  late ScaffoldMessengerState _messenger;
  /// The option the participant picks; starts on Sorty's recommendation.
  late String _choice = widget.sortData.decision;

  SortData get _sort => widget.sortData;

  static const _options = ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep'];

  bool get _keeping => _choice == 'Keep';

  // ── Flow gates ───────────────────────────────────────────────────────────
  // One answer per item: once it's accepted, put off or done, the other ways
  // of answering close, so two flows can't both act on it.

  /// An answer was given: accepted (or kept), put off, or done.
  bool get _decided => _accepted || _deferred || _completed || _swapListed;

  /// The option can still be picked: nothing decided and nothing saving.
  bool get _canPickOption => !_decided && !_rejecting;

  /// Offering to an organization, a hub or the usual drop-off is a way of
  /// going ahead with a give-away option. Not after "Decide later", once it's
  /// done, while "Not quite right" saves, for Keep, or after it's offered.
  bool get _canOffer => !_deferred && !_completed && !_rejecting && !_keeping && !_swapListed && _wishlistChoice != 'offer';

  /// "Mark as done" from here: only after accepting a drop-off option.
  bool get _canComplete => _accepted && !_keeping && !_completed;

  Map<String, dynamic> get _choiceFields => {
        'chosenDecision': _choice,
        'followedRecommendation': _choice == _sort.decision,
        if (_choice == 'Resell') ...{'resaleLow': _resale.low, 'resaleHigh': _resale.high},
      };

  /// Resale estimate, worked out even when Sorty suggested something else.
  ({int low, int high}) get _resale => _sort.resaleHigh > 0
      ? (low: _sort.resaleLow, high: _sort.resaleHigh)
      : DecisionService.resaleRange(_sort.price, _sort.conditionScore);

  String get _resaleText => _resale.low == _resale.high ? '\$${_resale.low}' : '\$${_resale.low}–\$${_resale.high}';

  /// A name the participant gave the item, e.g. "Old faithful".
  String? _name;

  Future<void> _rename() async {
    final field = TextEditingController(text: _name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Rename it', style: Figma.heading(22)),
        content: TextField(
          controller: field,
          autofocus: true,
          maxLength: 40,
          decoration: softInput('e.g. “Old faithful”'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: Figma.body(15, color: Figma.ink))),
          FilledButton(onPressed: () => Navigator.pop(ctx, field.text), style: primaryButton(), child: const Text('Save')),
        ],
      ),
    );
    if (name == null || !mounted) return;
    final trimmed = name.trim();
    setState(() => _name = trimmed.isEmpty ? null : trimmed);
    final ok = await widget.gateway.rename(_sort.sid, trimmed.isEmpty ? null : trimmed);
    if (!ok && mounted) _messenger.showSnackBar(const SnackBar(content: Text('Couldn’t save the name. Check your connection.')));
  }

  /// The drop-off spot picked in "Where to take it".
  DropOffLocation? _spot;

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
        const SnackBar(content: Text('We couldn’t confirm your last sort was saved. Check it in My closet.')),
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
    if (choiceSaved && last!.extra['rejected'] == true) _finishReject();
  }

  Color get _decisionColor => _colorFor(_sort.decision);

  static Color _colorFor(String decision) {
    switch (decision) {
      case 'Resell': return Figma.leafText;
      case 'Donate': return Figma.skyText;
      case 'Recycle': return Figma.goldText;
      case 'Repair': return Figma.coralText;
      case 'Keep': return Figma.lavenderText;
      default: return Figma.ink;
    }
  }

  Future<void> _accept() async {
    if (!_canPickOption) return;
    setState(() {
      _accepted = true;
      // A drop-off picked earlier doesn't apply to an item being kept.
      if (_keeping) _wishlistChoice = null;
    });
    // Keeping: nothing to drop off, so it skips the bag and earns no impact.
    _saveChoice(_keeping ? 'kept' : 'accepted', {..._choiceFields, if (_keeping) ...{'keepsake': _keepsake, 'wishlistChoice': null}});
    if (!_keeping) await _showDropOff();
  }

  /// Where to take it, shown right after "Yes".
  Future<void> _showDropOff() async {
    final choice = _choice;
    final position = LocationService.current();
    final color = _colorFor(choice);
    // Swiping it away counts as saving for later: it's already in the bag.
    final go = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: FutureBuilder(
          future: position,
          builder: (_, snapshot) => StatefulBuilder(builder: (ctx, setSheet) {
            final spots = LocationService.spotsFor(choice, snapshot.data);
            final spot = spots.contains(_spot) ? _spot : spots.firstOrNull;
            final waiting = snapshot.connectionState != ConnectionState.done;
            final away = spot == null ? null : LocationService.away(snapshot.data, spot.position);
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  IconBadge(Icons.place_rounded, color: color, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Where to take it', style: Figma.heading(24, weight: FontWeight.w700)),
                      Text(
                        spot == spots.firstOrNull ? 'Nearest spot to ${choice.toLowerCase()} it' : 'Your pick to ${choice.toLowerCase()} it',
                        style: Figma.body(14, color: Figma.muted),
                      ),
                    ]),
                  ),
                ]),
                if (choice == 'Resell') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: Figma.surface(Figma.limeSoft, radius: 14),
                    child: Text('Estimated worth: $_resaleText', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
                  ),
                ],
                const SizedBox(height: 16),
                if (spot == null)
                  Text('There’s no listed spot for this yet.', style: Figma.body(15, color: Figma.ink))
                else ...[
                  _spotMap(spot.position, snapshot.data),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Figma.field, borderRadius: BorderRadius.circular(18)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(spot.name, style: Figma.body(18, color: Figma.ink, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(spot.address, style: Figma.body(15, color: Figma.inkSoft)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        _infoPill(
                          Icons.near_me_rounded,
                          away != null ? '$away (straight line)' : waiting ? 'Finding your location…' : 'Turn on location for distance',
                          color,
                        ),
                        _infoPill(Icons.schedule_rounded, 'Check hours before you go', Figma.muted),
                      ]),
                    ]),
                  ),
                  if (spots.length > 1) ...[
                    const SizedBox(height: 14),
                    Text('Choose a place', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    for (final s in spots)
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          selected: s == spot,
                          onTap: () => setSheet(() => _spot = s),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: Icon(s == spot ? Icons.radio_button_checked : Icons.radio_button_off, color: s == spot ? Figma.forest : Figma.muted),
                          title: Text(s.name, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
                          subtitle: Text(
                            [s.address, if (LocationService.away(snapshot.data, s.position) case final a?) a].join(' · '),
                            style: Figma.body(13),
                          ),
                        ),
                      ),
                  ],
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(ctx, false),
                  icon: const Icon(Icons.shopping_bag_rounded, size: 22),
                  label: Text('Save to my bag for later', style: Figma.body(17, color: Colors.white, weight: FontWeight.w700)),
                  style: FilledButton.styleFrom(
                    backgroundColor: Figma.forest,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(56),
                    shape: Figma.pill,
                  ),
                ),
                if (spot != null) ...[
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(ctx, true),
                    icon: const Icon(Icons.directions_rounded, size: 20, color: Figma.forest),
                    label: Text('Get directions', style: Figma.body(15, color: Figma.forest, weight: FontWeight.w700)),
                    style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ],
                Text('It stays in your clear-out bag until you drop it off.', style: Figma.body(13, color: Figma.muted), textAlign: TextAlign.center),
              ]),
            );
          }),
        ),
      ),
    );
    final here = await position;
    final spot = LocationService.spotsFor(choice, here).contains(_spot) ? _spot : LocationService.nearest(choice, here);
    // A place the participant picked goes with the item into the clear-out bag.
    if (_spot != null && spot == _spot && mounted && _choice == choice) {
      _saveChoice('accepted', {..._choiceFields, 'plannedStop': _spot!.name});
    }
    if (go != true || spot == null) return;
    await launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '${spot.position.latitude},${spot.position.longitude}'}),
      mode: LaunchMode.externalApplication,
    );
  }

  /// A small map of the spot, and of the user when their position is known.
  Widget _spotMap(LatLng spot, LatLng? here) {
    final bounds = here == null
        ? null
        : LatLngBounds(
            southwest: LatLng(spot.latitude < here.latitude ? spot.latitude : here.latitude, spot.longitude < here.longitude ? spot.longitude : here.longitude),
            northeast: LatLng(spot.latitude > here.latitude ? spot.latitude : here.latitude, spot.longitude > here.longitude ? spot.longitude : here.longitude),
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 200,
        width: double.maxFinite,
        child: GoogleMap(
          // A new key once the position arrives, so the map re-centres.
          key: ValueKey(here),
          initialCameraPosition: CameraPosition(target: spot, zoom: 14),
          onMapCreated: (c) {
            if (bounds != null) {
              Future.delayed(const Duration(milliseconds: 300), () => c.animateCamera(CameraUpdate.newLatLngBounds(bounds, 40)));
            }
          },
          markers: {
            Marker(markerId: const MarkerId('spot'), position: spot, icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet)),
          },
          myLocationEnabled: here != null,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          zoomControlsEnabled: false,
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Figma.field, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: Figma.body(13, color: Figma.ink, weight: FontWeight.w600))),
        ]),
      );

  void _decideLater() {
    if (!_canPickOption) return;
    setState(() => _deferred = true);
    _saveChoice('later', {'decideBy': DateTime.now().add(const Duration(days: 30))});
  }

  /// Impact only counts once the participant confirms the item left the house.
  Future<void> _complete() async {
    if (!_canComplete) return;
    setState(() => _completed = true);
    _saveChoice('completed', {'completedVia': 'self-report'});
    celebrate(context, [
      Finished(
        decision: _choice,
        itemType: _sort.itemType,
        resaleDollars: _choice == 'Resell' ? ((_resale.low + _resale.high) / 2).round() : 0,
        offered: _wishlistChoice == 'offer',
      ),
    ]);
  }

  Future<void> _reject() async {
    if (!_canPickOption) return;
    final feedback = await showRejectReasonSheet(context);
    if (feedback == null || !mounted) return;
    // Only say it saved, and leave, once it really has.
    setState(() => _rejecting = true);
    final ok = await _saveChoice(feedback.status, feedback.toMap());
    if (!mounted) return;
    setState(() => _rejecting = false);
    if (!ok) return;
    // Going with another drop-off option: pick where to take it straight away.
    if (feedback.status == 'accepted') {
      setState(() => _choice = feedback.instead!);
      await _showDropOff();
      if (!mounted) return;
    }
    _finishReject();
  }

  void _finishReject() {
    _messenger.showSnackBar(const SnackBar(content: Text('Thanks, your feedback was saved.')));
    Navigator.pop(context, true);
  }

  void _leaveTo(int tab) {
    Navigator.pop(context, true);
    MainNavigation.navigationKey.currentState?.updateIndex(tab);
  }

  // Wording from the wireframes (screen 3): "Go with Donate" (P5 wanted gentler words).
  String get _acceptLabel => _choice == 'Keep' ? 'I’ll keep it' : 'Go with $_choice';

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
      decoration: Figma.card(Figma.goldSoft, radius: 14),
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

  /// Reserve the item for one organization and take it to them yourself.
  void _offerDirect(WishlistEntry org) {
    if (!_canOffer) return;
    final place = orgLocation(org.who);
    _acceptedBeforeOffer = _accepted;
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

  /// Take back an offer to an organization, as if it was never made.
  void _withdrawOffer() {
    if (_offeredTo == null || _completed) return;
    setState(() {
      _wishlistChoice = null;
      _offeredTo = null;
      _hub = null;
      _accepted = _acceptedBeforeOffer;
    });
    _saveChoice(_accepted ? 'accepted' : 'suggested', {
      'wishlistChoice': null,
      'offeredTo': null,
      'offeredDirect': null,
      'handoverHub': null,
      'handoverAddress': null,
    });
    _messenger.showSnackBar(const SnackBar(content: Text('Offer withdrawn')));
  }

  /// Post it to Swaps so someone else on Sorty can take it.
  Future<void> _offerForSwap() async {
    if (!_canPickOption) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Offer it for swap?', style: Figma.heading(22)),
        content: Text('Other people on Sorty will see this item and its photo in Swaps and can request it. You can take it off any time.',
            style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Figma.forest),
            child: const Text('Offer for swap'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted || !_canPickOption) return;
    setState(() => _swapListed = true);
    _saveChoice('accepted', {
      'chosenDecision': 'Swap',
      'followedRecommendation': false,
      'wishlistChoice': 'swap',
      'listed': true,
      'listedAt': DateTime.now(),
    });
  }

  /// Take it off Swaps; the other answers open again.
  void _unlistSwap() {
    if (!_swapListed) return;
    setState(() => _swapListed = false);
    _saveChoice('suggested', {'wishlistChoice': null, 'listed': false, 'chosenDecision': null});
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
    if (!_canOffer) return;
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
        backgroundColor: Figma.page,
        appBar: AppBar(
          backgroundColor: Figma.page,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Figma.ink, size: 32),
            onPressed: () => Navigator.pop(context, _accepted),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const PageHeader('Your result', subtitle: 'What we suggest, and your other options'),
              if (_itemSave != SaveResult.saved || _choiceUnsaved) _saveBanner(),
              Reveal(child: _summary()),
              const SizedBox(height: 12),
              Reveal(delay: const Duration(milliseconds: 220), child: _reasonCard()),
              const SizedBox(height: 20),
              _optionsList(),
              if (matches.isNotEmpty) ...[
                const SizedBox(height: 20),
                _wishlistCard(matches),
              ],
              const SizedBox(height: 20),
              if (_keeping && !_accepted) ...[
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (keepsake, label) in [(false, 'I’ll keep wearing it'), (true, 'It’s a keepsake')])
                    ChoiceChip(
                      label: Text(label),
                      selected: _keepsake == keepsake,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _keepsake = keepsake),
                      labelStyle: Figma.body(14, color: Figma.ink),
                      selectedColor: Figma.lime,
                      backgroundColor: Colors.white,
                      side: Figma.chipSide(_keepsake == keepsake),
                    ),
                ]),
                const SizedBox(height: 12),
              ],
              _bigButton(
                _swapListed
                    ? 'Offered for swap ✓'
                    : _accepted
                        ? (_keeping ? 'Keeping it ✓' : 'Accepted ✓')
                        : _deferred
                            ? 'Saved to decide later ✓'
                            : _acceptLabel,
                _accepted || _deferred || _swapListed ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                _canPickOption ? _accept : null,
              ),
              if (_accepted) ...[
                const SizedBox(height: 12),
                _keeping ? _keepNote() : _impactNote(),
              ],
              if (!_decided) ...[
                const SizedBox(height: 10),
                _plainButton(_rejecting ? 'Saving…' : 'Not quite right', Icons.close_rounded, _rejecting ? null : _reject),
                if (!_keeping) ...[
                  const SizedBox(height: 10),
                  _plainButton('Offer for swap', Icons.swap_horiz_rounded, _rejecting ? null : _offerForSwap),
                ],
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    onPressed: _rejecting ? null : _decideLater,
                    child: Text('Decide later', style: Figma.body(15, color: Figma.forest, weight: FontWeight.w700)),
                  ),
                ),
              ],
              if (_swapListed) ...[
                const SizedBox(height: 8),
                Text('It’s in Swaps now. When someone requests it, you’ll see it in Closet and can say yes or no thanks.',
                    style: Figma.body(14), textAlign: TextAlign.center),
                Center(
                  child: TextButton.icon(
                    onPressed: _unlistSwap,
                    icon: const Icon(Icons.undo_rounded, size: 18, color: Figma.ink),
                    label: Text('Take it off Swaps', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
                  ),
                ),
              ],
              if (_deferred) ...[
                const SizedBox(height: 8),
                Text('It’s under To do in My closet. We suggest looking again in 30 days; Sorty won’t send a reminder.', style: Figma.body(14), textAlign: TextAlign.center),
              ],
              const SizedBox(height: 16),
              _shareRow(),
              // The way out, whatever was chosen.
              const SizedBox(height: 24),
              _exitBar(),
            ],
          ),
        ),
      ),
    );
  }

  /// The recommendation, large, on a card in the decision's colour.
  Widget _summary() {
    final score = _sort.conditionScore;
    final color = _decisionColor;
    final icon = switch (_sort.decision) {
      'Resell' => Icons.sell_outlined,
      'Donate' => Icons.volunteer_activism_outlined,
      'Recycle' => Icons.recycling,
      'Repair' => Icons.build_outlined,
      _ => Icons.checkroom_outlined,
    };
    final white = Figma.body(14, color: Colors.white);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        // Darkens towards the corner, never lighter, so white text stays readable.
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color, Color.lerp(color, Figma.ink, 0.3)!]),
        borderRadius: BorderRadius.circular(22),
        boxShadow: Figma.lift,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 10),
            Text('Sorty recommends', style: white),
            Text(_sort.decision, style: Figma.heading(34, color: Colors.white, weight: FontWeight.w700)),
            InkWell(
              onTap: _rename,
              borderRadius: BorderRadius.circular(8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text(_name ?? _sort.itemType ?? 'Your item', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600))),
                const SizedBox(width: 6),
                Semantics(label: 'Rename', child: const Icon(Icons.edit_outlined, size: 16, color: Colors.white)),
              ]),
            ),
            const SizedBox(height: 8),
            Semantics(
              label: 'Condition score $score out of 5',
              excludeSemantics: true,
              child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                _Stars(score: score),
                Text('$score out of 5 · ${DecisionService.conditionLabel(score)}', style: white),
              ]),
            ),
            if (_sort.decision == 'Resell' || _choice == 'Resell') ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                child: Text('Estimated resale: $_resaleText',
                    style: Figma.body(14, color: Colors.white, weight: FontWeight.w700)),
              ),
            ],
          ]),
        ),
        const SizedBox(width: 12),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 2),
            image: widget.photo != null ? DecorationImage(image: localPhoto(widget.photo!), fit: BoxFit.cover) : null,
          ),
          child: widget.photo == null ? const Icon(Icons.image_outlined, size: 40, color: Colors.white) : null,
        ),
      ]),
    );
  }

  /// Why Sorty suggested it, as short points, plus what the person told us.
  Widget _reasonCard() {
    final damage = _sort.manualInputData.damageType ?? const <String>[];
    return SoftCard(
      title: 'Why this decision',
      icon: Icons.lightbulb_outline_rounded,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final point in reasonPoints(_sort.reason))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 7), child: Icon(Icons.circle, size: 7, color: Figma.forest)),
              const SizedBox(width: 10),
              Expanded(child: Text(point, style: Figma.body(17, color: Figma.ink))),
            ]),
          ),
        const SizedBox(height: 6),
        Text('What you told us', style: Figma.body(13, color: Figma.muted, weight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (_sort.itemType != null) TagChip(_sort.itemType!),
          TagChip(_sort.surveyData.brand == 'Not provided' ? 'No brand given' : 'Brand: ${_sort.surveyData.brand}'),
          if (damage.isEmpty) const TagChip('No damage') else for (final d in damage) TagChip(d, warning: true),
        ]),
        const SizedBox(height: 10),
        Text('Sorty doesn’t assess your photos yet. This advice comes from the brand and damage you enter.', style: Figma.body(13)),
      ]),
    );
  }

  Widget _keepNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.surface(Figma.limeSoft, radius: 16),
      child: Text(
        _keepsake
            ? 'Kept as a keepsake. We won’t prompt you to wear it or give it away.'
            : 'It’s back in your closet. Wearing clothes for longer is one of the simplest ways to cut fashion waste. '
                'We don’t count it as impact, since nothing left the house.',
        style: Figma.body(15, color: Figma.ink),
      ),
    );
  }

  /// What's next once accepted. Impact itself lives in Settings > Your impact.
  Widget _impactNote() {
    final done = ImpactService.doneLabel(_choice, offered: _wishlistChoice == 'offer');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.surface(Figma.mint, radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_completed)
          Text('Done ✓', style: Figma.body(15, color: Figma.leafText, weight: FontWeight.w700))
        else ...[
          Text('Not yet? It’s waiting in your clear-out bag, where you can plan one trip for everything.', style: Figma.body(13)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClearOutBagScreen())),
              style: primaryButton(),
              child: Text('Open my clear-out bag', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            ),
            FilledButton(
              onPressed: _complete,
              style: Figma.secondaryButton,
              child: Text(done, style: Figma.body(15, color: Figma.ink)),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _optionsList() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(header: true, child: Text('Your options', style: Figma.heading(22, weight: FontWeight.w700))),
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
    // Kept to about two lines each, so every tile is the same height. Tips
    // for a specific problem (such as a fabric shaver for pilling) are in
    // "Why this decision".
    final (icon, desc) = switch (option) {
      'Resell' => (Icons.sell_outlined, 'Sell it online or at a consignment store for about $_resaleText.'),
      'Keep' => (Icons.checkroom_outlined, 'Keep wearing it, or keep it as a keepsake.'),
      'Donate' => (Icons.volunteer_activism_outlined, 'Give it to a thrift store or charity near you.'),
      'Recycle' => (Icons.recycling, 'Drop it at a textile recycling bin or collection spot.'),
      _ => (Icons.build_outlined, 'Mend it with a tailor, or at a repair café where volunteers help.'),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        button: true,
        label: '$option${recommended ? ', recommended' : ''}',
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _canPickOption ? () => setState(() => _choice = option) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            // Selected: a lime fill, flat, with a filled radio. Others are
            // white cards with a light shadow. No outlines, so the size
            // never changes.
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? Figma.limeSoft : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: selected ? null : softShadow,
            ),
            child: Row(children: [
              IconBadge(icon, color: color, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(option, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700)),
                    if (recommended) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: Figma.card(Figma.forest, radius: 10),
                        child: Text('Recommended', style: Figma.body(12, color: Colors.white, weight: FontWeight.w700)),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 2),
                  // Fixed line counts keep all five tiles the same height.
                  LinesText(desc, style: Figma.body(13)),
                ]),
              ),
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? Figma.forest : Figma.muted),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _wishlistCard(List<WishlistEntry> matches) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: softCardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.favorite_rounded, color: Figma.forest, size: 20),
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
              if (_canOffer && orgLocation(m.who) != null)
                FilledButton(
                  onPressed: () => _offerDirect(m),
                  style: FilledButton.styleFrom(backgroundColor: Figma.forest, minimumSize: const Size(48, 44)),
                  child: Text('Offer', style: Figma.body(14, color: Colors.white, weight: FontWeight.w600)),
                ),
            ]),
          ),
        const SizedBox(height: 6),
        if (_offeredTo != null) ...[
          Text('Reserved for $_offeredTo! Take it to: ${orgLocation(_offeredTo!)?.address ?? _offeredTo}',
              style: Figma.body(14, color: Figma.leafText, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('It’s in your clear-out bag as its own stop. Check in there with their code.', style: Figma.body(13)),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _directions(_offeredTo!),
            icon: const Icon(Icons.directions, size: 18),
            label: Text('Get directions', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            style: FilledButton.styleFrom(backgroundColor: Figma.forest),
          ),
          if (!_completed)
            TextButton.icon(
              onPressed: _withdrawOffer,
              icon: const Icon(Icons.undo_rounded, size: 18, color: Figma.ink),
              label: Text('Withdraw offer', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
            ),
        ] else if (_wishlistChoice == 'offer')
          Text('Reserved! Drop it at: $_hub', style: Figma.body(14, color: Figma.leafText, weight: FontWeight.w600))
        else if (_deferred || _completed)
          Text(
            _deferred
                ? 'You’ve put this off, so offering it is paused. Pick an option in My closet first.'
                : 'This is already done, so it can’t be offered.',
            style: Figma.body(13, color: Figma.inkSoft),
          )
        else if (!_canOffer)
          const SizedBox.shrink()
        else
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(
              onPressed: _usualDropOff,
              style: Figma.secondaryButton,
              child: Text('Use the usual drop-off', style: Figma.body(15, color: Figma.ink)),
            ),
          ]),
      ]),
    );
  }

  /// `main`'s solid Accept button, with an icon.
  Widget _bigButton(String label, IconData icon, VoidCallback? onTap) {
    return SizedBox(
      height: 54,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 22),
        label: Text(label, style: Figma.body(17, color: Colors.white, weight: FontWeight.w700)),
        style: FilledButton.styleFrom(
          backgroundColor: Figma.forest,
          disabledBackgroundColor: Figma.forest.withValues(alpha: 0.75),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: Figma.pill,
        ),
      ),
    );
  }

  /// `main`'s quieter second button: grey-white with an outline.
  Widget _plainButton(String label, IconData icon, VoidCallback? onTap) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 22, color: Figma.inkSoft),
        label: Text(label, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700)),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide.none,
          elevation: 1,
          shadowColor: const Color(0x3317342A),
          shape: Figma.pill,
        ),
      ),
    );
  }

  /// Three equal tiles; the middle one, the likely next step, is filled.
  Widget _exitBar() {
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _exitTile('Home', Icons.home_rounded, () => _leaveTo(MainNavigationState.homeTab)),
        const SizedBox(width: 8),
        _exitTile('Sort another item', Icons.photo_camera_rounded, () => Navigator.pop(context, true), primary: true),
        const SizedBox(width: 8),
        _exitTile('See all items', Icons.checkroom_rounded, () => _leaveTo(MainNavigationState.closetTab)),
      ]),
    );
  }

  Widget _exitTile(String label, IconData icon, VoidCallback onTap, {bool primary = false}) {
    final radius = BorderRadius.circular(14);
    return Expanded(
      child: Semantics(
        button: true,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: primary
                ? BoxDecoration(
                    gradient: Figma.heroGradient,
                    borderRadius: radius,
                    boxShadow: Figma.lift,
                  )
                : softCardDecoration(radius: 14),
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: primary ? Colors.white.withValues(alpha: 0.2) : Figma.limeSoft, shape: BoxShape.circle),
                    child: Icon(icon, size: 18, color: primary ? Colors.white : Figma.forest),
                  ),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center, style: Figma.body(12, color: primary ? Colors.white : Figma.ink, weight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _shareRow() {
    return LinkCard(
      icon: Icons.ios_share_rounded,
      title: 'Share on your socials',
      subtitle: 'Tag @dreamstill',
      color: Figma.pinkText,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ShareScreen(photo: widget.photo, decision: _choice, itemType: _sort.itemType)),
      ),
    );
  }
}

/// Words ending in a full stop that don't end a sentence, such as brand names
/// ("Dr. Martens", "RW&Co.") and common abbreviations.
final List<String> _notSentenceEnds = [
  for (final brand in DecisionService.brandPrices.keys)
    for (final word in brand.split(' '))
      if (word.endsWith('.')) word,
  'Mr.', 'Mrs.', 'Ms.', 'St.', 'Co.', 'e.g.', 'i.e.',
];

/// Splits Sorty's reason into one point per sentence.
List<String> reasonPoints(String reason) {
  final points = <String>[];
  for (final piece in reason.split(RegExp(r'(?<=[.!?])\s+'))) {
    final p = piece.trim();
    if (p.isEmpty) continue;
    // Join back pieces that were cut after an abbreviation.
    if (points.isNotEmpty && _notSentenceEnds.any(points.last.endsWith)) {
      points.last = '${points.last} $p';
    } else {
      points.add(p);
    }
  }
  return points;
}

/// Five stars that pop in one after another (shown at once with reduced motion).
class _Stars extends StatefulWidget {
  const _Stars({required this.score});
  final int score;
  @override
  State<_Stars> createState() => _StarsState();
}

class _StarsState extends State<_Stars> with SingleTickerProviderStateMixin {
  // The first 300 ms are a pause, so no separate timer is left running.
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          final lit = i < widget.score;
          final t = ((_c.value * 1300 - 300) / 1000).clamp(0.0, 1.0);
          final pop = Curves.elasticOut.transform(((t - i * 0.18) / 0.4).clamp(0.0, 1.0));
          return Transform.scale(
            scale: lit ? pop : 1,
            child: Icon(lit ? Icons.star_rounded : Icons.star_outline_rounded, size: 22, color: Colors.white.withValues(alpha: lit ? 1 : 0.55)),
          );
        }),
      ),
    );
  }
}
