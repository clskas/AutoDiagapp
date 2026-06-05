import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppBadge extends StatelessWidget {
  final String text;
  final String variant;

  const AppBadge({super.key, required this.text, this.variant = 'g'});

  @override
  Widget build(BuildContext context) {
    final styles = {
      'g': (bg: AppColors.vertL, color: AppColors.vert),
      'o': (bg: const Color(0xFFFEF3E8), color: AppColors.orange),
      'r': (bg: const Color(0xFFFCEBEB), color: AppColors.rouge),
      'b': (bg: const Color(0xFFE6F1FB), color: AppColors.bleu),
    };
    final s = styles[variant] ?? styles['g']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
        style: TextStyle(
          color: s.color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          height: 1.2,
        )),
    );
  }
}
