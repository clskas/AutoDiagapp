import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBar extends StatelessWidget {
  final bool dark;

  const StatusBar({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: dark ? const Color(0xFF111111) : AppColors.vert,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('9:41', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
          Text('BT ● 3G 🔋', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 9)),
        ],
      ),
    );
  }
}
