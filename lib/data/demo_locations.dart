import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Vancouver drop-off spots for the demo map.
/// Coordinates are approximate (street-address level) and should be checked
/// before anything beyond user testing.
class DropOffLocation {
  const DropOffLocation(this.name, this.address, this.category, this.position);
  final String name;
  final String address;
  final String category; // Resell, Donate, Recycle, Repair
  final LatLng position;
}

const List<DropOffLocation> demoLocations = [
  DropOffLocation('Hunter & Hare', '311 W Cordova St, Gastown', 'Resell', LatLng(49.2848, -123.1108)),
  DropOffLocation('Mintage Vintage', '1714 Commercial Dr', 'Resell', LatLng(49.2700, -123.0697)),
  DropOffLocation('Front & Company', '3772 Main St', 'Resell', LatLng(49.2497, -123.1010)),
  DropOffLocation('Turnabout Luxury Resale', '3121 Granville St', 'Resell', LatLng(49.2585, -123.1390)),
  DropOffLocation('Value Village Vancouver', '1820 E Hastings St', 'Donate', LatLng(49.2810, -123.0697)),
  DropOffLocation('Salvation Army Thrift Store', '261 E 1st Ave (one of several)', 'Donate', LatLng(49.2697, -123.0995)),
  DropOffLocation('BC SPCA Thrift Store', 'Victoria Dr', 'Donate', LatLng(49.2510, -123.0650)),
  DropOffLocation('DTES Women\'s Centre', '302 Columbia St', 'Donate', LatLng(49.2818, -123.1015)),
  DropOffLocation('FabCycle', '312 Main St', 'Recycle', LatLng(49.2826, -123.0997)),
  DropOffLocation('H&M Garment Collecting', 'Robson St', 'Recycle', LatLng(49.2829, -123.1205)),
  DropOffLocation('UNIQLO RE.UNIQLO', '725 Granville St', 'Recycle', LatLng(49.2826, -123.1185)),
  DropOffLocation('Busy Bee Tailor', '2183 W 4th Ave, Kitsilano', 'Repair', LatLng(49.2683, -123.1555)),
  DropOffLocation('Main Street Mending Co.', '4391 Main St', 'Repair', LatLng(49.2455, -123.1010)),
  DropOffLocation('Vancouver Repair Café', 'Community centres (rotating)', 'Repair', LatLng(49.2627, -123.1140)),
  DropOffLocation('Sew & Sew Alterations', '873 Beatty St', 'Repair', LatLng(49.2775, -123.1125)),
];

/// Partner hubs where offered items are handed over (names match `demoHubs`).
const List<DropOffLocation> demoHubLocations = [
  DropOffLocation('DreamStill pop-up · Sat 11–3 · Mount Pleasant', 'Mount Pleasant Community Centre, 1 Kingsway', 'Hub', LatLng(49.2633, -123.1007)),
  DropOffLocation('Kits Community Centre front desk · weekdays', '2690 Larch St', 'Hub', LatLng(49.2618, -123.1625)),
  DropOffLocation('FabCycle drop-off bin · 312 Main St', '312 Main St', 'Hub', LatLng(49.2826, -123.0997)),
];

const LatLng vancouverCentre = LatLng(49.2700, -123.1100);

/// What the QR code at each location encodes, e.g. "sorty-checkin:fabcycle".
/// The short part after the colon doubles as a code to type in.
String checkInCode(DropOffLocation l) =>
    'sorty-checkin:${l.name.split(' · ').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '')}';

/// Accepts a scanned QR value or a typed short code.
bool matchesCheckIn(DropOffLocation l, String value) {
  final code = checkInCode(l);
  final v = value.trim().toLowerCase();
  return v == code || 'sorty-checkin:$v' == code;
}
