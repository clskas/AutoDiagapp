import 'dart:math' as math;
import 'package:flutter/material.dart';

class GaugeArc extends StatelessWidget {
  final double value;
  final double max;
  final Color color;
  final double size;

  const GaugeArc({
    super.key,
    required this.value,
    required this.max,
    required this.color,
    this.size = 62,
  });

  @override
  Widget build(BuildContext context) {
    final r = size / 2 - 5;
    final circ = 2 * math.pi * r;
    final pct = (value / max).clamp(0.0, 1.0);
    final dash = pct * circ;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArcPainter(r, circ, dash, color, size),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double r, circ, dash;
  final Color color;
  final double size;

  _ArcPainter(this.r, this.circ, this.dash, this.color, this.size);

  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2, cy = s.height / 2;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    const startAngle = -math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    final bgPaint = Paint()
      ..color = const Color(0xFFEEEEEE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle * (dash / circ), false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) =>
      old.dash != dash || old.color != color || old.size != size;
}
