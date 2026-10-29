import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/theme/figma.dart';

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
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  List<DropOffLocation> get _visible =>
      _category == null ? demoLocations : demoLocations.where((l) => l.category == _category).toList();

  double _hue(String category) => switch (category) {
        'Resell' => BitmapDescriptor.hueGreen,
        'Donate' => BitmapDescriptor.hueAzure,
        'Recycle' => BitmapDescriptor.hueYellow,
        'Repair' => BitmapDescriptor.hueOrange,
        _ => BitmapDescriptor.hueViolet,
      };

  Future<void> _directions(DropOffLocation l) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('${l.name} ${l.address} Vancouver BC')}');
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Figma.ink, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_category != null ? '$_category spots' : 'Drop-off spots', style: Figma.heading(22)),
      ),
      body: Column(children: [
        Expanded(
          flex: 3,
          child: GoogleMap(
            initialCameraPosition: const CameraPosition(target: vancouverCentre, zoom: 12),
            onMapCreated: (c) => _controller = c,
            myLocationButtonEnabled: false,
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
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final l = visible[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on, color: Figma.lavenderDark),
                title: Text(l.name, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
                subtitle: Text('${l.category} · ${l.address}', style: Figma.body(13)),
                trailing: IconButton(
                  tooltip: 'Directions to ${l.name}',
                  icon: const Icon(Icons.directions_outlined, color: Figma.ink),
                  onPressed: () => _directions(l),
                ),
                onTap: () => _focus(l),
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
        labelStyle: Figma.body(14, color: Figma.ink),
        selectedColor: Figma.pink,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? Figma.lavenderDark : const Color(0xFFE2DDE6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
