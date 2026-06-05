import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../widgets/section_label.dart';
import '../widgets/score_ring.dart';
import '../widgets/progress_bar.dart';
import '../widgets/badge.dart' as b;
import '../providers/vehicle_provider.dart';
import '../providers/dtc_provider.dart';
import '../providers/maintenance_provider.dart';
import '../providers/predictive_provider.dart';
import '../providers/translation_provider.dart';
import '../providers/obd_provider.dart';

class HealthScreen extends StatelessWidget {
  final void Function(String) go;

  const HealthScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<VehicleProvider>();
    final dtc = context.watch<DtcProvider>();
    final maint = context.watch<MaintenanceProvider>();
    final pred = context.watch<PredictiveProvider>();
    final tp = context.watch<TranslationProvider>();
    final obd = context.watch<ObdProvider>();
    final sensors = obd.sensorData.map((k, v) => MapEntry(k, v.value));
    final score = sensors.isNotEmpty ? vehicle.healthScoreFromSensors(sensors) : vehicle.healthScore;
    final profile = vehicle.activeProfile;
    final mileage = vehicle.activeVehicle?.mileage ?? 143000;

    final systems = [
      (tp.tr('health.engine'), (score + 8).clamp(0, 100), AppColors.vert),
      (tp.tr('health.fuel'), (score - 10).clamp(0, 100), AppColors.orange),
      (tp.tr('health.electrical'), (score + 19).clamp(0, 100), AppColors.vert),
      (tp.tr('health.exhaust'), dtc.activeCodes.where((c) => c.code.startsWith('P04')).isNotEmpty ? 48 : (score + 5).clamp(0, 100), AppColors.rouge),
      (tp.tr('health.braking'), (score + 13).clamp(0, 100), AppColors.vert),
    ];

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('health.title'), subtitle: vehicle.activeVehicle?.shortName ?? 'Toyota Corolla 2012', go: go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                CardWidget(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ScoreRing(value: score),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(color: AppColors.gris, fontSize: 11),
                          children: [
                            TextSpan(text: tp.tr('health.score_label')),
                            TextSpan(
                              text: score > 75 ? tp.tr('health.good') : score > 50 ? tp.tr('health.average') : tp.tr('health.low'),
                              style: TextStyle(
                                color: score > 75 ? AppColors.vert : score > 50 ? AppColors.orange : AppColors.rouge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(tp.tr('health.score_detail', {'count': '${systems.length}', 'dtc': '${dtc.activeCount}'}),
                        style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                    ],
                  ),
                ),
                if (profile.sessionCount > 0) ...[
                  const SizedBox(height: 8),
                  CardWidget(
                    child: Row(
                      children: [
                        const Icon(Icons.psychology, color: AppColors.bleu, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            profile.isLearned
                                ? 'Profil véhicule appris — ${profile.sessionCount} sessions'
                                : 'Apprentissage en cours — ${profile.sessionCount} session(s)',
                            style: const TextStyle(color: AppColors.noir, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(text: tp.tr('health.detail_section')),
                      ...systems.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _systemRow(s.$1, s.$2, s.$3),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => go('predictive'),
                  child: CardWidget(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 52, height: 52,
                          child: ScoreRing(value: pred.predictiveScore, strokeWidth: 4, fontSize: 13),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(tp.tr('health.predictive_link'),
                                    style: TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700)),
                                  const SizedBox(width: 6),
                                  Icon(Icons.auto_awesome, color: AppColors.bleu, size: 13),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                pred.totalCount > 0
                                  ? tp.tr('health.anomaly_status', {'count': '${pred.totalCount}', 'days': '${pred.daysToNextFailure}'})
                                  : tp.tr('home.no_anomaly'),
                                style: TextStyle(
                                  color: pred.totalCount > 0 ? AppColors.orange : AppColors.vert,
                                  fontSize: 9, fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(tp.tr('health.predictive_desc'),
                                style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.gris, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(text: tp.tr('health.maintenance_section', {'urgent': '${maint.urgentCount}'})),
                      ...maint.tasks.take(5).map((t) {
                        final isLast = t == maint.tasks.take(5).last;
                        return Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 7),
          child: _maintenanceItem(t.icon, t.label, t.formatRemaining(mileage),
            t.getStatus(mileage) == 'urgent' || t.getStatus(mileage) == 'overdue',
            isLast, tp),
                        );
                      }),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => go('maintenance'),
                          icon: const Icon(Icons.check_circle_outline, size: 14),
                          label: Text(tp.tr('health.mark_done'),
                            style: TextStyle(fontSize: 10)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.vert,
                            side: const BorderSide(color: AppColors.vert),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        NavBar(active: 'health', go: go),
      ],
    );
  }

  Widget _systemRow(String label, int value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.noir, fontSize: 10)),
            Text('$value/100',
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 2),
        ProgBar(value: value.toDouble(), max: 100, color: color),
      ],
    );
  }

  Widget _maintenanceItem(String icon, String label, String km, bool urgent, bool isLast, TranslationProvider tp) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                  style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w600)),
                Text(km,
                  style: const TextStyle(color: AppColors.gris, fontSize: 9)),
              ],
            ),
          ),
          b.AppBadge(text: urgent ? tp.tr('health.badge_soon') : tp.tr('health.badge_ok'), variant: urgent ? 'o' : 'g'),
        ],
      ),
    );
  }
}
