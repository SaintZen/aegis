import 'package:flutter/material.dart';

/// Hollow glyph. Two open rings, empty center.
///
/// The Hollow is a cavity that holds a signal. It does not use the Anchor
/// mark. The center stays empty so the glyph stays a hollow.
class HollowMark extends StatelessWidget {
  const HollowMark({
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
        painter: _HollowMarkPainter(color: color),
      ),
    );
  }
}

class _HollowMarkPainter extends CustomPainter {
  const _HollowMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = (s * 0.07).clamp(1.4, 5.0);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final center = Offset(size.width / 2, size.height / 2);
    final outer = s * 0.36;
    canvas.drawCircle(center, outer, paint);
    canvas.drawCircle(center, outer * 0.58, paint);
  }

  @override
  bool shouldRepaint(covariant _HollowMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
