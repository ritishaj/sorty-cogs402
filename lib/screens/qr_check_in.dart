import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sorty/data/demo_locations.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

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
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          PageHeader('Check in', subtitle: 'Scan the Sorty code at ${widget.location.name}', icon: Icons.qr_code_scanner),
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
                  color: Figma.limeSoft,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  child: Text('Camera not available. Type the code under the QR instead.', style: Figma.body(15), textAlign: TextAlign.center),
                ),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: Figma.body(14, color: Figma.goldText, weight: FontWeight.w600)),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: softCardDecoration(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Or type the code', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
              Text('It’s printed under the QR code.', style: Figma.body(13)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _try,
                    style: Figma.body(16, color: Figma.ink),
                    decoration: softInput('e.g. fabcycle', icon: Icons.pin_outlined),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _try(_code.text),
                  style: primaryButton(),
                  child: Text('Check in', style: Figma.body(15, color: Colors.white, weight: FontWeight.w700)),
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

