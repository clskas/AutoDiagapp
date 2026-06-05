import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ScoreRing extends StatelessWidget {
  final int value;
  final double size;
  final double strokeWidth;
  final double fontSize;
  final Color? overrideColor;

  const ScoreRing({
    super.key,
    required this.value,
    this.size = 88,
    this.strokeWidth = 7,
    this.fontSize = 20,
    this.overrideColor,
  });

  Color get _color =>
    overrideColor ??
    (value > 75 ? AppColors.vert : value > 50 ? AppColors.orange : AppColors.rouge);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(value / 100, _color, strokeWidth),
          ),
          Text('$value',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: _color,
            )),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double pct;
  final Color color;
  final double strokeWidth;

  _RingPainter(this.pct, this.color, this.strokeWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r = (size.width / 2) - (strokeWidth / 2) - 2;

    final bgPaint = Paint()
      ..color = const Color(0xFFEEEEEE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(cx, cy), r, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -math.pi * 0.75,
      math.pi * 1.5 * pct,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.pct != pct || old.color != color;
}
