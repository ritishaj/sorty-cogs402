import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:sorty/data/demo_locations.dart' show DropOffLocation, vancouverCentre;
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/location_service.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/screens/qr_check_in.dart';
import 'package:sorty/services/rewards_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/services/trip_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/celebration.dart';

/// The calendar event's title.
String dropOffTitle(int items) => 'Sorty drop-off: $items item${items == 1 ? '' : 's'}';

/// Clear-out bag: everything accepted but not dropped off yet, grouped into
/// one trip, with a planned day and QR check-in at each stop.
class ClearOutBagScreen extends StatefulWidget {
  const ClearOutBagScreen({super.key, this.records});
  /// Tests pass their own items; the app reads the signed-in user's.
  final Stream<List<SortRecord>>? records;
  @override
  State<ClearOutBagScreen> createState() => _ClearOutBagScreenState();
}

class _ClearOutBagScreenState extends State<ClearOutBagScreen> {
  late final Stream<List<SortRecord>>? _stream = widget.records ??
      (FirebaseAuth.instance.currentUser == null ? null : SortService.userSortRecords(FirebaseAuth.instance.currentUser!.uid));
  /// Where the user is; stops are ordered from here when known.
  LatLng? _here;

  @override
  void initState() {
    super.initState();
    LocationService.current().then((p) {
      if (mounted && p != null) setState(() => _here = p);
    });
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _planDay(List<TripStop> stops, DateTime? current) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
      helpText: 'Which day will you drop it off?',
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: current != null ? TimeOfDay.fromDateTime(current) : const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Around what time?',
    );
    if (time == null || !mounted) return;
    final when = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    final ok = await SortService.planDropoff({
      for (final s in stops)
        for (final r in s.items) r.id: s.location.name,
    }, when);
    if (!mounted) return;
    _snack(ok ? 'Planned for ${shortDate(when)}. Add it to your calendar so you don’t forget.' : 'Couldn’t save. Check your connection.');
  }

  Future<void> _addToCalendar(List<TripStop> stops, DateTime when) async {
    final details = [
      'Your Sorty clear-out trip:',
      for (var i = 0; i < stops.length; i++)
        '${i + 1}. ${stops[i].location.name} (${stops[i].location.address}): ${stops[i].items.map((r) => r.itemType ?? 'item').join(', ')}',
      '',
      'Directions: ${TripService.directionsUrl(stops)}',
      'Check in with the QR code at each stop in the Sorty app.',
    ].join('\n');
    await launchUrl(
      googleCalendarUrl(
        title: dropOffTitle(stops.fold<int>(0, (n, s) => n + s.items.length)),
        start: when,
        end: when.add(const Duration(hours: 1)),
        details: details,
        location: stops.first.location.address,
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _checkIn(TripStop stop) async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => QrCheckInScreen(location: stop.location)));
    if (ok != true || !mounted) return;
    final saved = await SortService.completeItems(stop.items.map((r) => r.id).toList(), via: 'qr', location: stop.location.name);
    if (!mounted) return;
    _snack(saved
        ? 'Checked in at ${stop.location.name}. +${stop.items.length * RewardsService.pointsCheckIn} points!'
        : 'Couldn’t save. Check your connection.');
    if (saved) celebrate(context, stop.items.map(finishedFrom).toList());
  }

  Future<void> _doneWithoutCode(TripStop stop) async {
    final saved = await SortService.completeItems(stop.items.map((r) => r.id).toList(), via: 'self-report', location: stop.location.name);
    if (!mounted) return;
    _snack(saved
        ? 'Marked as done. No points, since points only come from QR check-ins (${RewardsService.pointsCheckIn} each).'
        : 'Couldn’t save. Check your connection.');
    if (saved) celebrate(context, stop.items.map(finishedFrom).toList());
  }

  Future<void> _changePlace(TripStop stop) async {
    final options = TripService.alternatives(stop, from: _here);
    final picked = await showModalBottomSheet<DropOffLocation>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              Text('Drop off somewhere else', style: Figma.heading(20)),
              const SizedBox(height: 4),
              Text('Places that take ${stop.location.category.toLowerCase()} items', style: Figma.body(14)),
              const SizedBox(height: 8),
              for (final l in options)
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.name, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
                    subtitle: Text(
                      [l.address, if (LocationService.away(_here, l.position) case final away?) away].join(' · '),
                      style: Figma.body(13),
                    ),
                    trailing: l == stop.location ? const Icon(Icons.check_circle, color: Figma.forest) : null,
                    onTap: () => Navigator.pop(ctx, l),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == stop.location || !mounted) return;
    final ok = await SortService.setPlannedStop(stop.items.map((r) => r.id).toList(), picked.name);
    if (!mounted) return;
    _snack(ok ? 'Changed to ${picked.name}.' : 'Couldn’t save. Check your connection.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: StreamBuilder<List<SortRecord>>(
        stream: _stream,
        builder: (context, snapshot) {
          const header = PageHeader('Clear-out bag', subtitle: 'Everything waiting to be dropped off', icon: Icons.shopping_bag_outlined);
          Widget message(String text) => ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  header,
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: softCardDecoration(),
                    child: Text(text, style: Figma.body(16), textAlign: TextAlign.center),
                  ),
                ],
              );
          if (snapshot.hasError) return message('Couldn’t load your bag.');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Figma.forest));
          final bag = snapshot.data!.where((r) => r.inBag).toList();
          if (bag.isEmpty) {
            return message('Your bag is empty. When you accept a recommendation, the item goes in here until you drop it off.');
          }
          final stops = TripService.plan(bag, start: _here ?? vancouverCentre);
          final planned = bag.map((r) => r.plannedDropoffAt).whereType<DateTime>().fold<DateTime?>(
              null, (a, b) => a == null || b.isBefore(a) ? b : a);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              header,
              Semantics(header: true, child: Text('Your items', style: Figma.heading(22, weight: FontWeight.w700))),
              const SizedBox(height: 4),
              Text('${bag.length} item${bag.length == 1 ? '' : 's'} · ${stops.length} stop${stops.length == 1 ? '' : 's'} · one trip', style: Figma.body(14)),
              const SizedBox(height: 12),
              for (var i = 0; i < stops.length; i++) _stopCard(i + 1, stops[i]),
              const SizedBox(height: 6),
              _planCard(stops, planned),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => launchUrl(TripService.directionsUrl(stops), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.directions_outlined),
                label: Text('Open the trip in Google Maps', style: Figma.body(15, color: Figma.forest, weight: FontWeight.w700)),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Figma.forest,
                  minimumSize: const Size.fromHeight(52),
                  side: Figma.fieldSide,
                  shape: Figma.pill,
                ),
              ),
              const SizedBox(height: 14),
              Text(RewardsService.pointsHelp, style: Figma.body(13)),
            ],
          );
        },
      ),
    );
  }

  Widget _planCard(List<TripStop> stops, DateTime? planned) {
    final now = DateTime.now();
    final overdue = planned != null && planned.isBefore(DateTime(now.year, now.month, now.day));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Figma.surface(planned == null ? Figma.limeSoft : Figma.paper, radius: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.event_outlined, color: Figma.forest, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('Plan your drop-off', style: Figma.heading(21))),
        ]),
        const SizedBox(height: 6),
        const SizedBox(height: 4),
        if (planned == null)
          Text('Bags by the door tend to stay there. Pick a day and we’ll help you remember. +${RewardsService.pointsCheckIn} pts for each item you check in.', style: Figma.body(14))
        else
          Text(
            overdue
                ? 'You planned ${shortDate(planned)}, but these are still in the bag. Pick a new day?'
                : 'Drop-off day: ${shortDate(planned)} at ${shortTime(planned)}',
            style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600),
          ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            onPressed: () => _planDay(stops, planned),
            icon: const Icon(Icons.event_outlined, size: 18),
            label: Text(planned == null ? 'Pick a day' : 'Change day', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            style: primaryButton(),
          ),
          if (planned != null && !overdue)
            FilledButton.icon(
              onPressed: () => _addToCalendar(stops, planned),
              icon: const Icon(Icons.event_available_outlined, size: 18),
              label: Text('Add to your calendar', style: Figma.body(15, color: Figma.ink)),
              style: Figma.secondaryButton,
            ),
        ]),
      ]),
    );
  }

  Widget _stopCard(int n, TripStop stop) {
    final l = stop.location;
    final what = l.category == 'Hub' ? 'Partner hub' : l.category;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: softCardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(gradient: Figma.heroGradient, borderRadius: BorderRadius.circular(10)),
            child: Text('$n', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.name, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
              Text('$what · ${l.address}', style: Figma.body(13)),
              if (LocationService.away(_here, l.position) case final away?)
                Text('$away (straight line)', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w700)),
            ]),
          ),
          if (TripService.alternatives(stop).length > 1)
            TextButton.icon(
              onPressed: () => _changePlace(stop),
              icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
              label: Text('Change', style: Figma.body(14, color: Figma.forest, weight: FontWeight.w700)),
            ),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: stop.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final r = stop.items[i];
              return SizedBox(
                width: 64,
                child: Column(children: [
                  SizedBox(width: 56, height: 56, child: GarmentPhoto(url: r.frontUrl, radius: 10)),
                  const SizedBox(height: 2),
                  Semantics(container: true, child: Text(r.title, style: Figma.body(11), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          FilledButton.icon(
            onPressed: () => _checkIn(stop),
            icon: const Icon(Icons.qr_code_scanner, size: 18),
            label: Text('Check in with QR', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            style: primaryButton(),
          ),
          TextButton(
            onPressed: () => _doneWithoutCode(stop),
            child: Text('Done, no code (no points)', style: Figma.body(14, color: Figma.inkSoft)),
          ),
        ]),
      ]),
    );
  }
}
