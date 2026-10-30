import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/theme/figma.dart';

/// Scan the QR code posted at a drop-off spot. Pops `true` when the code
/// matches [location]. A typed code works too, in case the camera can't.
class QrCheckInScreen extends StatefulWidget {
  const QrCheckInScreen({super.key, required this.location});
  final DropOffLocation location;
  @override
  State<QrCheckInScreen> createState() => _QrCheckInScreenState();
}

class _QrCheckInScreenState extends State<QrCheckInScreen> {
  final _code = TextEditingController();
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _try(String value) {
    if (_done) return;
    if (matchesCheckIn(widget.location, value)) {
      _done = true;
      Navigator.pop(context, true);
    } else {
      setState(() => _error = value.startsWith('sorty-checkin:')
          ? 'That code is for a different spot. Make sure you’re at ${widget.location.name}.'
          : 'That doesn’t look like a Sorty check-in code.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Figma.ink),
        title: Text('Check in', style: Figma.heading(24)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text('Scan the Sorty code at ${widget.location.name}', style: Figma.body(16, color: Figma.ink)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 300,
              child: MobileScanner(
                onDetect: (capture) {
                  final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
                  if (value != null) _try(value);
                },
                errorBuilder: (context, error) => Container(
                  color: Figma.pink,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  child: Text('Camera not available. Type the code under the QR instead.', style: Figma.body(15), textAlign: TextAlign.center),
                ),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: Figma.body(14, color: Figma.orange, weight: FontWeight.w600)),
          ],
          const SizedBox(height: 20),
          Text('Or type the code', style: Figma.body(14, color: Figma.muted)),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _code,
                textInputAction: TextInputAction.done,
                onSubmitted: _try,
                decoration: InputDecoration(
                  hintText: 'e.g. fabcycle',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => _try(_code.text),
              style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark),
              child: const Text('Check in'),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Printable check-in codes for every demo location, so a researcher can
/// show one on another screen (or print it) during a walkthrough.
class PartnerCodesScreen extends StatelessWidget {
  const PartnerCodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = [...demoLocations, ...demoHubLocations];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Figma.ink),
        title: Text('Check-in QR codes', style: Figma.heading(22)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: all.length + 1,
        separatorBuilder: (_, __) => const Divider(height: 32),
        itemBuilder: (_, i) {
          if (i == 0) {
            return Text(
              'Demo only. In a real rollout each partner would post its code at the counter or bin.',
              style: Figma.body(14),
            );
          }
          final l = all[i - 1];
          final code = checkInCode(l);
          return Column(children: [
            Text(l.name, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            QrImageView(data: code, size: 200, backgroundColor: Colors.white),
            SelectableText(code.split(':').last, style: Figma.body(15, color: Figma.ink)),
          ]);
        },
      ),
    );
  }
}
