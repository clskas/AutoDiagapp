import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(text,
        style: const TextStyle(
          color: AppColors.vert,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        )),
    );
  }
}
