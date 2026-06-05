import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/badge.dart' as b;

class BrandScreen extends StatelessWidget {
  const BrandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: AppColors.vertD,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
            child: Column(
              children: [
                Container(
                  width: 68, height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.vert,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: AppColors.vert.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))],
                  ),
                  child: const Center(child: Text('🔧', style: TextStyle(fontSize: 34))),
                ),
                const SizedBox(height: 10),
                const Text('AutoDiag',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                const SizedBox(height: 2),
                const Text('DIAGNOSTIC OBD-II INTELLIGENT',
                  style: TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 2.5)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PALETTE DE COULEURS',
                  style: TextStyle(color: AppColors.vert, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 7,
                  crossAxisSpacing: 7,
                  childAspectRatio: 2.2,
                  children: [
                    _colorCard(AppColors.vertD, 'Vert Forêt', '#074A1C', Colors.white),
                    _colorCard(AppColors.vert, 'Vert Signal', '#0A6E2A', Colors.white),
                    _colorCard(AppColors.orange, 'Orange Alerte', '#E87A1A', Colors.white),
                    _colorCard(AppColors.gcl, 'Gris Surface', '#F4F4F4', AppColors.gris, border: true),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('TYPOGRAPHIE',
                  style: TextStyle(color: AppColors.vert, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.gcl,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AutoDiag',
                        style: TextStyle(color: AppColors.vertD, fontSize: 18, fontWeight: FontWeight.w800)),
                      Text('Affichage — Bold 800',
                        style: TextStyle(color: AppColors.gris, fontSize: 8)),
                      SizedBox(height: 6),
                      Text('Connectez. Diagnostiquez. Anticipez.',
                        style: TextStyle(color: AppColors.vertD, fontSize: 12, fontWeight: FontWeight.w600)),
                      Text('Sous-titre — Bold 600',
                        style: TextStyle(color: AppColors.gris, fontSize: 8)),
                      SizedBox(height: 6),
                      Text('Corps de texte — OBD-II, précis, universel.',
                        style: TextStyle(color: AppColors.gris, fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('BADGES STATUT',
                  style: TextStyle(color: AppColors.vert, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    b.AppBadge(text: '✓ Normal', variant: 'g'),
                    b.AppBadge(text: '⚠ Attention', variant: 'o'),
                    b.AppBadge(text: '🔴 Critique', variant: 'r'),
                    b.AppBadge(text: '🔮 Prédictif', variant: 'b'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _colorCard(Color bg, String label, String hex, Color textColor, {bool border = false}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: border ? Border.all(color: const Color(0xFFDDDDDD)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
            style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w700)),
          Text(hex,
            style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 8)),
        ],
      ),
    );
  }
}
