import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

/// The illustration at the bottom of Home: a ball of yarn in the middle of a
/// wreath, with one strand looping out through the clothes and into two
/// people's hands. Clothes keep circulating in the community, not just leave.
/// Drawn in code, in Sorty's greens and warm peach, so it's sharp at any size.
class ClosetScene extends StatelessWidget {
  const ClosetScene({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AspectRatio(aspectRatio: 1.05, child: CustomPaint(painter: _WreathPainter())),
    );
  }
}

const _peach = Color(0xFFF2A88E);
const _peachDark = Color(0xFFE38C70);
const _olive = Color(0xFFB9C83C);
const _oliveDark = Color(0xFF8FA22A);
const _yellow = Color(0xFFE6E45A);
const _hair = Color(0xFF3A2A22);
const _skinLight = Color(0xFFF3C2A6);
const _skinDeep = Color(0xFF9A6247);
const _trousers = Color(0xFF3E2A20);

class _WreathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    final c = Offset(size.width / 2, size.height / 2);
    final r = s * 0.4;
    Paint fill(Color col) => Paint()..color = col;

    // A ring of small leaves.
    for (var i = 0; i < 46; i++) {
      final a = i / 46 * 2 * pi;
      // Leave gaps where the people stand.
      final deg = (a * 180 / pi) % 360;
      if ((deg > 160 && deg < 215) || (deg < 25 || deg > 340)) continue;
      final jitter = (i % 3 - 1) * s * 0.012;
      final p = c + Offset.fromDirection(a, r + jitter);
      _leaf(canvas, p, a + pi / 2 + (i.isEven ? 0.5 : -0.5), s * 0.03, s * 0.014, fill(i % 4 == 0 ? _yellow : _olive));
    }

    // Big leaves and sprigs.
    _bigLeaf(canvas, c + Offset(s * 0.02, -r * 0.95), s * 0.11, -0.3, fill(_olive));
    _bigLeaf(canvas, c + Offset(-r * 0.55, r * 0.72), s * 0.1, 2.6, fill(_olive));
    _sprig(canvas, c + Offset(-r * 0.15, r * 1.0), s * 0.12, -1.75, fill(_yellow));

    // Flowers and dots.
    _flower(canvas, c + Offset(-r * 0.3, -r * 0.82), s * 0.028, fill(_olive), fill(_oliveDark));
    _flower(canvas, c + Offset(r * 0.12, r * 0.92), s * 0.032, fill(_yellow), fill(_oliveDark));
    _flower(canvas, c + Offset(-r * 0.85, r * 0.45), s * 0.022, fill(_olive), fill(_oliveDark));
    for (final o in [Offset(-r * 0.62, -r * 0.18), Offset(-r * 0.62, r * 0.42), Offset(r * 0.68, r * 0.35)]) {
      canvas.drawCircle(c + o, s * 0.016, fill(_yellow));
    }

    // One strand from the ball through both people's hands and the clothes.
    final u = s * 0.01;
    final ball = c + Offset(0, s * 0.03);
    final leftHand = c + Offset(-r, s * 0.02) + Offset(13 * u, -13 * u);
    final rightHand = c + Offset(r, s * 0.02) + Offset(-13 * u, -13 * u);
    final tank = c + Offset(-r * 0.62, -r * 0.62);
    final top = c + Offset(r * 0.6, -r * 0.55);
    final trousers = c + Offset(r * 0.55, r * 0.68);
    final strand = Path()
      ..moveTo(ball.dx - s * 0.1, ball.dy + s * 0.06)
      ..cubicTo(ball.dx - s * 0.25, ball.dy + s * 0.12, leftHand.dx + s * 0.02, leftHand.dy + s * 0.12, leftHand.dx, leftHand.dy)
      ..cubicTo(leftHand.dx - s * 0.03, leftHand.dy - s * 0.1, tank.dx - s * 0.06, tank.dy + s * 0.08, tank.dx, tank.dy)
      ..cubicTo(tank.dx + s * 0.1, tank.dy - s * 0.12, top.dx - s * 0.12, top.dy - s * 0.14, top.dx, top.dy)
      ..cubicTo(top.dx + s * 0.08, top.dy + s * 0.08, rightHand.dx + s * 0.04, rightHand.dy - s * 0.08, rightHand.dx, rightHand.dy)
      ..cubicTo(rightHand.dx - s * 0.04, rightHand.dy + s * 0.12, trousers.dx + s * 0.08, trousers.dy - s * 0.1, trousers.dx, trousers.dy)
      ..cubicTo(trousers.dx - s * 0.08, trousers.dy + s * 0.1, ball.dx + s * 0.16, ball.dy + s * 0.2, ball.dx + s * 0.08, ball.dy + s * 0.1);
    canvas.drawPath(strand, Paint()
      ..color = _peachDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0065
      ..strokeCap = StrokeCap.round);

    // Clothes in the wreath.
    _tank(canvas, c + Offset(-r * 0.62, -r * 0.62), s * 0.11, -0.35, fill(_peach));
    _trousersShape(canvas, c + Offset(r * 0.55, r * 0.68), s * 0.13, -0.9, fill(_yellow));

    // A top on a hanger, up in the wreath.
    _centreTop(canvas, c + Offset(r * 0.6, -r * 0.62), s * 0.17, arrows: false);

    // The yarn ball in the middle, with needles.
    _yarnBall(canvas, c + Offset(0, s * 0.03), s * 0.14);

    // Two people reaching in.
    _personLeft(canvas, c + Offset(-r * 1.0, s * 0.02), s);
    _personRight(canvas, c + Offset(r * 1.0, s * 0.02), s);
  }

  void _leaf(Canvas canvas, Offset at, double angle, double len, double wid, Paint p) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, -len / 2)
      ..quadraticBezierTo(wid, 0, 0, len / 2)
      ..quadraticBezierTo(-wid, 0, 0, -len / 2)
      ..close();
    canvas.drawPath(path, p);
    canvas.restore();
  }

  /// A rounded leaf with cut-in slits, like a monstera.
  void _bigLeaf(Canvas canvas, Offset at, double size, double angle, Paint p) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: size * 1.1, height: size * 0.9), p);
    // Slits cut in from the edge on both sides, and a middle vein.
    final cut = Paint()
      ..color = Figma.page
      ..strokeWidth = size * 0.06
      ..strokeCap = StrokeCap.butt;
    for (final side in [-1.0, 1.0]) {
      for (final y in [-0.22, 0.0, 0.22]) {
        final edgeX = side * size * 0.55 * sqrt(max(0.0, 1 - pow(y / 0.45, 2)));
        canvas.drawLine(Offset(edgeX, y * size), Offset(side * size * 0.17, y * size * 0.6), cut);
      }
    }
    canvas.drawLine(Offset(0, -size * 0.4), Offset(0, size * 0.4), Paint()
      ..color = _oliveDark
      ..strokeWidth = size * 0.035);
    canvas.restore();
  }

  void _sprig(Canvas canvas, Offset at, double len, double angle, Paint p) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.drawLine(Offset(0, -len / 2), Offset(0, len / 2), Paint()
      ..color = p.color
      ..strokeWidth = len * 0.025
      ..strokeCap = StrokeCap.round);
    for (var i = 0; i < 6; i++) {
      final y = -len / 2 + len * (0.12 + i * 0.15);
      _leaf(canvas, Offset(len * 0.09, y), 0.9, len * 0.2, len * 0.08, p);
      _leaf(canvas, Offset(-len * 0.09, y), -0.9, len * 0.2, len * 0.08, p);
    }
    canvas.restore();
  }

  void _flower(Canvas canvas, Offset at, double r, Paint petal, Paint middle) {
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(at + Offset.fromDirection(i * 2 * pi / 5 - pi / 2, r * 0.75), r * 0.55, petal);
    }
    canvas.drawCircle(at, r * 0.38, middle);
  }

  void _tank(Canvas canvas, Offset at, double size, double angle, Paint p) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final w = size, h = size * 1.2;
    final path = Path()
      ..moveTo(-w * 0.28, -h / 2)
      ..quadraticBezierTo(0, -h * 0.25, w * 0.28, -h / 2)
      ..lineTo(w * 0.32, -h / 2)
      ..quadraticBezierTo(w * 0.38, -h * 0.18, w * 0.5, -h * 0.08)
      ..lineTo(w * 0.5, h / 2)
      ..lineTo(-w * 0.5, h / 2)
      ..lineTo(-w * 0.5, -h * 0.08)
      ..quadraticBezierTo(-w * 0.38, -h * 0.18, -w * 0.32, -h / 2)
      ..close();
    canvas.drawPath(path, p);
    canvas.restore();
  }

  void _trousersShape(Canvas canvas, Offset at, double size, double angle, Paint p) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final w = size * 0.7, h = size * 1.3;
    final path = Path()
      ..moveTo(-w / 2, -h / 2)
      ..lineTo(w / 2, -h / 2)
      ..lineTo(w * 0.55, h / 2)
      ..lineTo(w * 0.1, h / 2)
      ..lineTo(0, -h * 0.05)
      ..lineTo(-w * 0.1, h / 2)
      ..lineTo(-w * 0.55, h / 2)
      ..close();
    canvas.drawPath(path, p);
    canvas.drawRect(Rect.fromLTWH(-w / 2, -h / 2, w, h * 0.08), Paint()..color = _olive);
    canvas.restore();
  }

  /// A ball of yarn: a circle wound with strands, and two knitting needles.
  void _yarnBall(Canvas canvas, Offset c, double r) {
    final needle = Paint()
      ..color = _oliveDark
      ..strokeWidth = r * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + Offset(-r * 1.25, -r * 1.1), c + Offset(r * 0.6, r * 0.5), needle);
    canvas.drawLine(c + Offset(r * 1.25, -r * 1.1), c + Offset(-r * 0.6, r * 0.5), needle);
    canvas.drawCircle(c + Offset(-r * 1.25, -r * 1.1), r * 0.12, Paint()..color = _yellow);
    canvas.drawCircle(c + Offset(r * 1.25, -r * 1.1), r * 0.12, Paint()..color = _yellow);
    canvas.drawCircle(c, r, Paint()..color = _peach);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    final wind = Paint()
      ..color = _peachDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round;
    // Two sets of curved wraps crossing each other, like a wound ball.
    for (var k = 0; k < 7; k++) {
      canvas.drawCircle(c + Offset(r * 1.5, -r * 1.5), r * (1.1 + k * 0.28), wind);
    }
    final wind2 = Paint()
      ..color = _peachDark.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.05;
    for (var k = 0; k < 6; k++) {
      canvas.drawCircle(c + Offset(-r * 1.7, -r * 0.2), r * (1.0 + k * 0.3), wind2);
    }
    // A soft shadow on one side gives it roundness.
    canvas.drawCircle(c + Offset(r * 0.35, r * 0.35), r, Paint()..color = _peachDark.withValues(alpha: 0.18));
    canvas.restore();
    // A little heart sitting on the ball.
    final h = c + Offset(r * 0.55, -r * 1.25);
    final heart = Path()
      ..moveTo(h.dx, h.dy + r * 0.22)
      ..cubicTo(h.dx - r * 0.35, h.dy - r * 0.05, h.dx - r * 0.15, h.dy - r * 0.32, h.dx, h.dy - r * 0.12)
      ..cubicTo(h.dx + r * 0.15, h.dy - r * 0.32, h.dx + r * 0.35, h.dy - r * 0.05, h.dx, h.dy + r * 0.22)
      ..close();
    canvas.drawPath(heart, Paint()..color = Figma.coral);
  }

  void _centreTop(Canvas canvas, Offset c, double size, {bool arrows = true}) {
    final w = size, h = size * 0.85;
    final top = c.dy - h * 0.42;
    // Hanger.
    final wire = Paint()
      ..color = Figma.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.012
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: Offset(c.dx, top - h * 0.16), radius: size * 0.035), pi, pi * 1.3, false, wire);
    canvas.drawLine(Offset(c.dx, top - h * 0.12), Offset(c.dx - w * 0.24, top), wire);
    canvas.drawLine(Offset(c.dx, top - h * 0.12), Offset(c.dx + w * 0.24, top), wire);
    // Body with sleeves.
    final body = Path()
      ..moveTo(c.dx - w * 0.2, top)
      ..lineTo(c.dx - w * 0.5, top + h * 0.5)
      ..lineTo(c.dx - w * 0.38, top + h * 0.6)
      ..lineTo(c.dx - w * 0.24, top + h * 0.32)
      ..lineTo(c.dx - w * 0.26, top + h * 0.95)
      ..lineTo(c.dx + w * 0.26, top + h * 0.95)
      ..lineTo(c.dx + w * 0.24, top + h * 0.32)
      ..lineTo(c.dx + w * 0.38, top + h * 0.6)
      ..lineTo(c.dx + w * 0.5, top + h * 0.5)
      ..lineTo(c.dx + w * 0.2, top)
      ..close();
    canvas.drawPath(body, Paint()..color = _peach);
    // Hem and collar.
    canvas.drawRect(Rect.fromLTRB(c.dx - w * 0.26, top + h * 0.85, c.dx + w * 0.26, top + h * 0.95), Paint()..color = _olive);
    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx - w * 0.07, top + h * 0.04), width: w * 0.16, height: h * 0.1), Paint()..color = _yellow);
    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx + w * 0.07, top + h * 0.04), width: w * 0.16, height: h * 0.1), Paint()..color = _yellow);
    // Cuff leaves.
    _leaf(canvas, Offset(c.dx - w * 0.43, top + h * 0.53), -0.6, w * 0.07, w * 0.03, Paint()..color = _peachDark);
    _leaf(canvas, Offset(c.dx + w * 0.43, top + h * 0.53), 0.6, w * 0.07, w * 0.03, Paint()..color = _peachDark);
    if (!arrows) return;
    // Recycle arrows.
    final rc = Offset(c.dx, top + h * 0.52);
    final rr = w * 0.12;
    final arrow = Paint()
      ..color = _yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final start = -pi / 2 + i * 2 * pi / 3 + 0.25;
      canvas.drawArc(Rect.fromCircle(center: rc, radius: rr), start, 2 * pi / 3 - 0.5, false, arrow);
      final end = start + 2 * pi / 3 - 0.5;
      final tip = rc + Offset.fromDirection(end, rr);
      final dir = end + pi / 2;
      canvas.drawLine(tip, tip + Offset.fromDirection(dir + pi * 0.78, w * 0.05), arrow);
      canvas.drawLine(tip, tip + Offset.fromDirection(dir - pi * 0.78, w * 0.05), arrow);
    }
  }

  /// A person on the left with a tote bag, one arm reaching to the centre.
  void _personLeft(Canvas canvas, Offset at, double s) {
    final u = s * 0.01;
    // Skirt and legs.
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - 5 * u, at.dy + 2 * u)
        ..lineTo(at.dx + 6 * u, at.dy + 2 * u)
        ..lineTo(at.dx + 9 * u, at.dy + 19 * u)
        ..lineTo(at.dx - 8 * u, at.dy + 19 * u)
        ..close(),
      Paint()..color = _oliveDark,
    );
    final leg = Paint()
      ..color = _skinLight
      ..strokeWidth = 2.2 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at + Offset(-3 * u, 19 * u), at + Offset(-4 * u, 25 * u), leg);
    canvas.drawLine(at + Offset(4 * u, 19 * u), at + Offset(5 * u, 25 * u), leg);
    canvas.drawOval(Rect.fromCenter(center: at + Offset(-4.5 * u, 26 * u), width: 4 * u, height: 2 * u), Paint()..color = _hair);
    canvas.drawOval(Rect.fromCenter(center: at + Offset(5.5 * u, 26 * u), width: 4 * u, height: 2 * u), Paint()..color = _hair);
    // Top.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: at + Offset(0, -4 * u), width: 11 * u, height: 13 * u), Radius.circular(4 * u)),
        Paint()..color = _yellow);
    // Arm reaching right.
    final arm = Paint()
      ..color = _skinLight
      ..strokeWidth = 2.4 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at + Offset(4 * u, -7 * u), at + Offset(12 * u, -12 * u), arm);
    canvas.drawCircle(at + Offset(13 * u, -13 * u), 1.6 * u, Paint()..color = _skinLight);
    // Other arm holding a tote.
    canvas.drawLine(at + Offset(-4 * u, -6 * u), at + Offset(-7 * u, 2 * u), arm);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: at + Offset(-8 * u, 7 * u), width: 8 * u, height: 8 * u), Radius.circular(2 * u)),
        Paint()..color = _peach);
    canvas.drawArc(Rect.fromCenter(center: at + Offset(-8 * u, 3 * u), width: 5 * u, height: 5 * u), pi, pi, false, Paint()
      ..color = _peachDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 * u);
    // Head and hair.
    canvas.drawCircle(at + Offset(1 * u, -15 * u), 4.2 * u, Paint()..color = _skinLight);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - 3.5 * u, at.dy - 15 * u)
        ..quadraticBezierTo(at.dx - 3 * u, at.dy - 21 * u, at.dx + 2 * u, at.dy - 19.5 * u)
        ..quadraticBezierTo(at.dx + 5 * u, at.dy - 19 * u, at.dx + 4.5 * u, at.dy - 16 * u)
        ..quadraticBezierTo(at.dx, at.dy - 17 * u, at.dx - 1 * u, at.dy - 14 * u)
        ..quadraticBezierTo(at.dx - 2 * u, at.dy - 8 * u, at.dx - 6 * u, at.dy - 7 * u)
        ..quadraticBezierTo(at.dx - 5 * u, at.dy - 11 * u, at.dx - 3.5 * u, at.dy - 15 * u)
        ..close(),
      Paint()..color = _hair,
    );
  }

  /// A person on the right with a bun and scissors, reaching to the centre.
  void _personRight(Canvas canvas, Offset at, double s) {
    final u = s * 0.01;
    // Trousers.
    final legs = Paint()
      ..color = _trousers
      ..strokeWidth = 4 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at + Offset(-2 * u, 2 * u), at + Offset(-4 * u, 20 * u), legs);
    canvas.drawLine(at + Offset(2 * u, 2 * u), at + Offset(6 * u, 19 * u), legs);
    canvas.drawOval(Rect.fromCenter(center: at + Offset(-4.5 * u, 22.5 * u), width: 4 * u, height: 2 * u), Paint()..color = _hair);
    canvas.drawOval(Rect.fromCenter(center: at + Offset(7 * u, 21.5 * u), width: 4 * u, height: 2 * u), Paint()..color = _hair);
    // Top.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: at + Offset(0, -4 * u), width: 10 * u, height: 13 * u), Radius.circular(3.5 * u)),
        Paint()..color = _olive);
    // Arm reaching left.
    final arm = Paint()
      ..color = _skinDeep
      ..strokeWidth = 2.4 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at + Offset(-4 * u, -7 * u), at + Offset(-12 * u, -12 * u), arm);
    canvas.drawCircle(at + Offset(-13 * u, -13 * u), 1.6 * u, Paint()..color = _skinDeep);
    // Other arm with scissors.
    canvas.drawLine(at + Offset(4 * u, -6 * u), at + Offset(6 * u, 2 * u), arm);
    final blade = Paint()
      ..color = _oliveDark
      ..strokeWidth = 0.9 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at + Offset(6 * u, 3 * u), at + Offset(3 * u, -2 * u), blade);
    canvas.drawLine(at + Offset(6 * u, 3 * u), at + Offset(9 * u, -1 * u), blade);
    canvas.drawCircle(at + Offset(5.5 * u, 4.5 * u), 1 * u, blade..style = PaintingStyle.stroke);
    canvas.drawCircle(at + Offset(7.5 * u, 4.5 * u), 1 * u, blade);
    // Head, hair and bun.
    canvas.drawCircle(at + Offset(-1 * u, -15 * u), 4.2 * u, Paint()..color = _skinDeep);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - 5 * u, at.dy - 16 * u)
        ..quadraticBezierTo(at.dx - 4 * u, at.dy - 20.5 * u, at.dx + 1 * u, at.dy - 19.5 * u)
        ..quadraticBezierTo(at.dx + 4 * u, at.dy - 18 * u, at.dx + 3.5 * u, at.dy - 13 * u)
        ..quadraticBezierTo(at.dx + 1 * u, at.dy - 16 * u, at.dx - 5 * u, at.dy - 16 * u)
        ..close(),
      Paint()..color = _hair,
    );
    canvas.drawCircle(at + Offset(2.5 * u, -20.5 * u), 2.4 * u, Paint()..color = _hair);
  }

  @override
  bool shouldRepaint(_WreathPainter old) => false;
}
