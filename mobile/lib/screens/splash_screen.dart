import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  final void Function(String) go;

  const SplashScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.vertD,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.vert,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.vert.withValues(alpha: 0.18),
                            blurRadius: 0,
                            spreadRadius: 10,
                          ),
                          BoxShadow(
                            color: AppColors.vert.withValues(alpha: 0.07),
                            blurRadius: 0,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                      child: const Center(child: Text('🔧', style: TextStyle(fontSize: 42))),
                    ),
                    const SizedBox(height: 20),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: const Text(
                        'AutoDiag',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'DIAGNOSTIC OBD-II INTELLIGENT',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 2.5),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Connectez votre véhicule. Diagnostiquez. Anticipez les pannes avant qu\'elles arrivent.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.6),
                    ),
                    const SizedBox(height: 34),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => go('connect'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vert,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text(
                          '🔌 Connecter mon véhicule',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => go('login'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white54,
                          side: const BorderSide(color: Colors.white24),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text('J\'ai déjà un compte', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      '🔒 Données véhicule chiffrées',
                      style: TextStyle(color: Colors.white24, fontSize: 9),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
