import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/coolant_alert_service.dart';
import '../theme/app_theme.dart';

class CoolantAlertOverlay extends StatelessWidget {
  final Widget child;

  const CoolantAlertOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Consumer<CoolantAlertService>(
          builder: (context, svc, _) {
            if (!svc.state.isActive) return const SizedBox.shrink();
            final critical = svc.state.level == CoolantAlertLevel.critical;
            return Material(
              color: AppColors.rouge.withValues(alpha: 0.95),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 64,
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        critical ? 'ALERTE CRITIQUE MOTEUR' : 'ATTENTION TEMPÉRATURE',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${svc.state.temperature.toStringAsFixed(1)} °C',
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        svc.state.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => svc.acknowledge(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.rouge,
                          ),
                          child: const Text('J\'ai compris — acquitter', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
