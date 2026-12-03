import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/screens/my_sorts.dart' show decisionColor;
import 'package:sorty/services/location_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Map (Figma: "Map"): pinned Vancouver drop-off spots, filterable by decision.
class MapScreen extends StatefulWidget {
  final String? decision;
  const MapScreen({super.key, this.decision});

  @override
  MapScreenState createState() => MapScreenState();
}

class MapScreenState extends State<MapScreen> {
  static const _categories = ['Resell', 'Donate', 'Recycle', 'Repair'];
  String? _category;
  GoogleMapController? _controller;

  @override
  void initState() {
    super.initState();
    _category = _categories.contains(widget.decision) ? widget.decision : null;
    LocationService.current().then((p) {
      if (!mounted || p == null) return;
      setState(() => _here = p);
      _controller?.animateCamera(CameraUpdate.newLatLngZoom(p, 12));
    });
  }

  /// The user's position, when they allow it.
  LatLng? _here;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Nearest first when the position is known.
  List<DropOffLocation> get _visible {
    final spots = demoLocations.where((l) => _category == null || l.category == _category).toList();
    final here = _here;
    if (here != null) spots.sort((a, b) => LocationService.km(here, a.position).compareTo(LocationService.km(here, b.position)));
    return spots;
  }

  double _hue(String category) => switch (category) {
        'Resell' => BitmapDescriptor.hueGreen,
        'Donate' => BitmapDescriptor.hueAzure,
        'Recycle' => BitmapDescriptor.hueYellow,
        'Repair' => BitmapDescriptor.hueOrange,
        _ => BitmapDescriptor.hueViolet,
      };

  Future<void> _directions(DropOffLocation l) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('${l.name} ${l.address} Vancouver BC')}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _focus(DropOffLocation l) {
    _controller?.animateCamera(CameraUpdate.newLatLngZoom(l.position, 15));
    _controller?.showMarkerInfoWindow(MarkerId(l.name));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: AppBar(
        backgroundColor: Figma.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Figma.ink, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_category != null ? '$_category spots' : 'Drop-off spots', style: Figma.heading(24, weight: FontWeight.w700)),
      ),
      body: Column(children: [
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: softShadow),
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: _here ?? vancouverCentre, zoom: 12),
              onMapCreated: (c) => _controller = c,
              myLocationEnabled: _here != null,
              myLocationButtonEnabled: _here != null,
              mapToolbarEnabled: false,
              markers: visible
                  .map((l) => Marker(
                        markerId: MarkerId(l.name),
                        position: l.position,
                        icon: BitmapDescriptor.defaultMarkerWithHue(_hue(l.category)),
                        infoWindow: InfoWindow(title: l.name, snippet: '${l.category} · tap for directions', onTap: () => _directions(l)),
                      ))
                  .toSet(),
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            children: [
              _filter(null, 'All'),
              for (final c in _categories) _filter(c, c),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: visible.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final l = visible[i];
              final color = l.category == 'Hub' ? Figma.lavenderDark : decisionColor(l.category);
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: Ink(
                  decoration: softCardDecoration(radius: 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _focus(l),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                      child: Row(children: [
                        IconBadge(Icons.location_on_outlined, color: color),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.name, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text.rich(
                              TextSpan(children: [
                                TextSpan(text: l.category),
                                if (LocationService.away(_here, l.position) case final away? when !l.address.contains('rotating'))
                                  TextSpan(text: ' · $away', style: Figma.body(13, color: Figma.lavenderDark, weight: FontWeight.w700)),
                              ]),
                              style: Figma.body(13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(l.address, style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ]),
                        ),
                        IconButton(
                          tooltip: 'Directions to ${l.name}',
                          icon: const Icon(Icons.directions_outlined, color: Figma.lavenderDark),
                          onPressed: () => _directions(l),
                        ),
                      ]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _filter(String? value, String label) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _category = value),
        labelStyle: Figma.body(14, color: selected ? Colors.white : Figma.ink, weight: FontWeight.w600),
        selectedColor: Figma.lavenderDark,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? Figma.lavenderDark : Figma.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
