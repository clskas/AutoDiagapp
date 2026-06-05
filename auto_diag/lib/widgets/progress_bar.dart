import 'package:flutter/material.dart';

class ProgBar extends StatelessWidget {
  final double value;
  final double max;
  final Color color;
  final double height;

  const ProgBar({
    super.key,
    required this.value,
    this.max = 100,
    this.color = const Color(0xFF0A6E2A),
    this.height = 5,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (value / max).clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: pct,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
