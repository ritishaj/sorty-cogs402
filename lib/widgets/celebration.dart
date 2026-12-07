import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/everyday_impact.dart';
import 'package:sorty/services/impact_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// One finished item (or a stop's worth), for the celebration.
class Finished {
  const Finished({required this.decision, this.itemType, this.resaleDollars = 0, this.offered = false});
  final String decision;
  final String? itemType;
  final int resaleDollars;
  final bool offered;
}

Finished finishedFrom(SortRecord r) => Finished(
      decision: r.finalDecision,
      itemType: r.itemType,
      resaleDollars: r.finalDecision == 'Resell' && r.resaleHigh > 0 ? ((r.resaleLow + r.resaleHigh) / 2).round() : 0,
      offered: r.wishlistChoice == 'offer',
    );

/// Confetti and a light-hearted comparison when something is done
/// (dropped off, sold, repaired or handed over). The comparisons use the
/// same estimates as the impact page, rounded into something you can picture.
Future<void> celebrate(BuildContext context, List<Finished> items, {Random? random}) {
  if (items.isEmpty) return Future.value();
  final line = funnyLine(items, random: random);
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black38,
    pageBuilder: (ctx, _, __) => _Celebration(title: celebrationTitle(items), line: line),
  );
}

String celebrationTitle(List<Finished> items) {
  if (items.length > 1) return '${items.length} items done! 🎉';
  final f = items.single;
  if (f.offered) return 'Handed over! 🎉';
  if (f.decision == 'SwapIn') return 'Swapped in! 🎉';
  return switch (f.decision) {
    'Resell' => 'Sold! 🎉',
    'Repair' => 'Fixed it! 🎉',
    'Recycle' => 'Recycled! 🎉',
    _ => 'Dropped off! 🎉',
  };
}

/// Something about the size of [kg], for "your closet lost the weight of…".
String thingWeighing(double kg) {
  if (kg < 0.15) return 'a banana 🍌';
  if (kg < 0.3) return 'a smartphone 📱';
  if (kg < 0.5) return 'a can of soup 🥫';
  if (kg < 0.8) return 'a basketball 🏀';
  if (kg < 1.5) return 'a pineapple 🍍';
  if (kg < 3) return 'a chihuahua 🐕';
  if (kg < 7) return 'a bowling ball 🎳';
  return 'a very full suitcase 🧳';
}

/// One funny comparison, picked at random from the ones that fit.
String funnyLine(List<Finished> items, {Random? random}) {
  final r = random ?? Random();
  if (items.every((f) => f.decision == 'SwapIn')) {
    const swapLines = [
      'New-to-you! That’s one less brand-new piece that had to be made 🧵',
      'Fresh fit, zero factory. Your wardrobe just levelled up 🔁👕',
      'Somebody’s “done with it” is your “where has this been all my life” ✨',
    ];
    return swapLines[r.nextInt(swapLines.length)];
  }
  final impact = ImpactService.total(items.map((f) => (itemType: f.itemType, decision: f.decision)));
  final showers = (impact.waterLitres / ImpactService.litresPerShower).round();
  final km = (impact.co2Kg / EverydayImpact.kgCo2PerKm).round();
  final cash = items.fold(0, (n, f) => n + f.resaleDollars);
  final lines = <String>[
    'Your closet just lost about the weight of ${thingWeighing(impact.kgDiverted)}. It feels lighter already.',
    if (showers >= 1) 'That’s ${EverydayImpact.plural(showers, 'shower')} of water saved. Go on, sing an encore 🚿🎤',
    if (showers >= 1) 'Enough water for ${EverydayImpact.plural(showers, 'shower')}. Your rubber duck salutes you 🦆',
    if (km >= 1) 'CO₂-wise, that’s like your car taking a $km km nap 🚗💤',
    if (km >= 1) 'You just saved the CO₂ of a $km km drive. Somewhere, a tailpipe sighs with relief 😮‍💨',
    if (cash > 0) 'Cha-ching! About \$$cash back in your pocket. Treat yourself (to something secondhand) 💸',
    if (items.any((f) => f.decision == 'Repair')) 'Fixed, not binned. Your sewing kit is officially a superhero 🧵🦸',
  ];
  return lines[r.nextInt(lines.length)];
}

class _Celebration extends StatefulWidget {
  const _Celebration({required this.title, required this.line});
  final String title;
  final String line;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  final _pieces = List.generate(70, (i) => _Piece(Random(i)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!still && !_c.isAnimating && _c.value == 0) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      // Confetti over the whole screen; taps go through to the card.
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(animation: _c, builder: (_, __) => CustomPaint(painter: _ConfettiPainter(_pieces, _c.value))),
        ),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.title, style: Figma.heading(28, weight: FontWeight.w700), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(widget.line, style: Figma.body(17, color: Figma.ink), textAlign: TextAlign.center),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: primaryButton(),
                    child: Text('Nice!', style: Figma.body(17, color: Colors.white, weight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}

class _Piece {
  _Piece(Random r)
      : x = r.nextDouble(),
        delay = r.nextDouble() * 0.3,
        speed = 0.7 + r.nextDouble() * 0.6,
        drift = (r.nextDouble() - 0.5) * 0.25,
        spin = r.nextDouble() * 6,
        size = 6 + r.nextDouble() * 6,
        color = _colors[r.nextInt(_colors.length)];
  final double x, delay, speed, drift, spin, size;
  final Color color;
  static const _colors = [Figma.lime, Figma.forest, Color(0xFFF2B53B), Color(0xFFE86F5A), Color(0xFF6FA8DC), Color(0xFFB48EDB)];
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);
  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final paint = Paint();
    for (final p in pieces) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final y = -20 + local * p.speed * (size.height + 40);
      final x = (p.x + p.drift * local) * size.width;
      paint.color = p.color.withValues(alpha: 1 - local * 0.6);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * local * pi);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
