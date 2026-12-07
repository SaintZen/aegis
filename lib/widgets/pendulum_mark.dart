import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Pendulum glyph. Used for the Scram control and the app mark.
///
/// A hub, a rod, and a bob. Drawn as strokes so it stays legible from the
/// HUD size up to the monolith. Not the Anchor.
class PendulumMark extends StatelessWidget {
  const PendulumMark({
    super.key,
    required this.size,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PendulumMarkPainter(color: color),
      ),
    );
  }
}

class _PendulumMarkPainter extends CustomPainter {
  const _PendulumMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = (s * 0.055).clamp(1.25, 7.0);
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;

    final hub = Offset(size.width * 0.50, size.height * 0.16);
    // Fixed swing so the mark reads as a pendulum rather than a plumb line.
    const angle = 0.46;
    final length = size.height * (s < 28 ? 0.52 : 0.50);
    final bob = Offset(
      hub.dx + length * math.sin(angle),
      hub.dy + length * math.cos(angle),
    );
    final bobR = s * (s < 28 ? 0.20 : 0.155);

    canvas.drawLine(hub, bob, strokePaint);
    canvas.drawCircle(hub, s * 0.075, strokePaint);
    canvas.drawCircle(hub, math.max(1.0, s * 0.028), fill);

    canvas.drawCircle(bob, bobR, strokePaint);
    if (s >= 28) {
      canvas.drawCircle(bob, bobR * 0.55, strokePaint);
    }
    canvas.drawCircle(bob, math.max(1.2, bobR * 0.16), fill);
  }

  @override
  bool shouldRepaint(covariant _PendulumMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
