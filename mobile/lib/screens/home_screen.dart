import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../widgets/section_label.dart';
import '../widgets/score_ring.dart';
import '../providers/obd_provider.dart';
import '../providers/vehicle_provider.dart';
import '../providers/dtc_provider.dart';
import '../providers/maintenance_provider.dart';
import '../providers/predictive_provider.dart';
import '../providers/translation_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/fleet_alert_provider.dart';

class HomeScreen extends StatefulWidget {
  final void Function(String) go;

  const HomeScreen({super.key, required this.go});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isFleetManager) {
        context.read<FleetAlertProvider>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final obd = context.watch<ObdProvider>();
    final vehicle = context.watch<VehicleProvider>();
    final dtc = context.watch<DtcProvider>();
    final maint = context.watch<MaintenanceProvider>();
    final pred = context.watch<PredictiveProvider>();
    final tp = context.watch<TranslationProvider>();
    final auth = context.watch<AuthProvider>();
    final fleetAlerts = context.watch<FleetAlertProvider>();

    final temp = obd.sensorData['temp']?.value ?? 88;
    final bat = obd.sensorData['battery']?.value ?? 13.8;
    final vehicleLabel = vehicle.activeVehicle?.displayName ?? 'Toyota Corolla 2012 · 143 000 km';

    return Column(
      children: [
        const StatusBar(),
        TopBar(subtitle: vehicleLabel, go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                ..._alertBanners(context, tp, dtc, pred, maint),
                _quickActions(context, tp, auth, obd),
                if (auth.isFleetManager) ...[
                  const SizedBox(height: 10),
                  _fleetSummary(context, tp, fleetAlerts, vehicle),
                ],
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.6,
                  children: [
                    _metricCard('💚', '${vehicle.healthScore}/100', tp.tr('home.health_score'), AppColors.orange, () => widget.go('health')),
                    _metricCard('🌡️', '${temp.round()}°C', tp.tr('home.temperature'), AppColors.vert, () => widget.go('live')),
                    _metricCard('🔋', '${bat.toStringAsFixed(1)}V', tp.tr('home.battery'), AppColors.vert, () => widget.go('live')),
                    _metricCard('⚠️', '${dtc.activeCount} ${tp.tr('home.dtc_active')}', tp.tr('dtc.title'), dtc.activeCount > 0 ? AppColors.orange : AppColors.vert, () => widget.go('dtc')),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => widget.go('predictive'),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.blanc,
                      border: Border.all(color: const Color(0xFFE0E8F0)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: ScoreRing(value: pred.predictiveScore, strokeWidth: 3, fontSize: 11),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    tp.tr('home.predictive_ia'),
                                    style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.auto_awesome, color: AppColors.bleu, size: 12),
                                ],
                              ),
                              const SizedBox(height: 1),
                              Text(
                                pred.totalCount > 0
                                    ? tp.tr('home.anomaly_count', {'count': '${pred.totalCount}', 'days': '${pred.daysToNextFailure}'})
                                    : tp.tr('home.no_anomaly'),
                                style: TextStyle(
                                  color: pred.totalCount > 0 ? AppColors.orange : AppColors.vert,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.gris, size: 18),
                      ],
                    ),
                  ),
                ),
                if (!obd.isConnected) ...[
                  const SizedBox(height: 10),
                  _emptyConnectionHint(tp),
                ],
              ],
            ),
          ),
        ),
        NavBar(active: 'home', go: widget.go),
      ],
    );
  }

  List<Widget> _alertBanners(
    BuildContext context,
    TranslationProvider tp,
    DtcProvider dtc,
    PredictiveProvider pred,
    MaintenanceProvider maint,
  ) {
    final banners = <Widget>[];

    if (dtc.activeCount > 0) {
      banners.add(_alertBanner(
        icon: '⚠️',
        title: tp.tr('home.alert.dtc_alert', {'count': '${dtc.activeCount}'}),
        subtitle: dtc.activeCodes.take(2).map((c) => c.title).join(' + '),
        color: AppColors.orange,
        onTap: () => widget.go('dtc'),
        showChevron: true,
      ));
    }
    if (pred.hasCriticalPredictions) {
      banners.add(_alertBanner(
        icon: '🤖',
        title: tp.tr('home.alert.predictive_alert', {'count': '${pred.criticalPredictions.length}'}),
        subtitle: pred.criticalPredictions.map((p) => p.title).join(', '),
        color: AppColors.orange,
        onTap: () => widget.go('predictive'),
        showChevron: true,
      ));
    }
    if (maint.urgentCount > 0) {
      banners.add(_alertBanner(
        icon: '🔧',
        title: tp.tr('home.alert.maintenance_alert', {'count': '${maint.urgentCount}'}),
        subtitle: maint.urgentTasks.map((t) => t.label).join(', '),
        color: AppColors.rouge,
        onTap: () => widget.go('health'),
        showChevron: true,
      ));
    }

    return banners;
  }

  Widget _alertBanner({
    required String icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
    bool showChevron = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: AppColors.gris, fontSize: 10)),
                  ],
                ),
              ),
              if (showChevron) const Icon(Icons.chevron_right, color: AppColors.gris, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActions(BuildContext context, TranslationProvider tp, AuthProvider auth, ObdProvider obd) {
    final actions = <({String icon, String label, String screen})>[
      (icon: '🔌', label: obd.isConnected ? 'OBD connecté' : 'Connecter OBD', screen: 'connect'),
      (icon: '📡', label: 'Données live', screen: 'live'),
      (icon: '⚠️', label: 'Codes défaut', screen: 'dtc'),
      (icon: '💚', label: 'Santé véhicule', screen: 'health'),
    ];

    if (auth.isMechanic) {
      actions.addAll([
        (icon: '🔧', label: 'Garage / dossiers', screen: 'garage'),
        (icon: '👥', label: 'Communauté', screen: 'community'),
        (icon: '🧪', label: 'Test ELM327', screen: 'elm327'),
      ]);
    }
    if (auth.isFleetManager) {
      actions.add((icon: '🚛', label: 'Tableau flotte', screen: 'fleet'));
    }

    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(text: 'Actions rapides'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: actions.map((a) => _quickChip(a.icon, a.label, () => widget.go(a.screen))).toList(),
          ),
        ],
      ),
    );
  }

  Widget _quickChip(String icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.gcl,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(color: AppColors.noir, fontSize: 9, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _fleetSummary(BuildContext context, TranslationProvider tp, FleetAlertProvider alerts, VehicleProvider vehicle) {
    final count = vehicle.vehicles.isNotEmpty ? vehicle.vehicles.length : 5;
    final unread = alerts.unreadCount;

    return GestureDetector(
      onTap: () => widget.go('fleet'),
      child: CardWidget(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.bleu.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Text('🚛', style: TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tp.tr('fleet.title'),
                    style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count véhicules · ${unread > 0 ? '$unread alerte(s)' : 'Aucune alerte'}',
                    style: const TextStyle(color: AppColors.gris, fontSize: 9),
                  ),
                ],
              ),
            ),
            if (alerts.loading)
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.vert))
            else
              const Icon(Icons.chevron_right, color: AppColors.gris, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _emptyConnectionHint(TranslationProvider tp) {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aucune connexion OBD active',
            style: TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Connectez un boîtier ELM327 ou utilisez le mode démo pour explorer l\'application.',
            style: TextStyle(color: AppColors.gris, fontSize: 9, height: 1.4),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.go('connect'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.vert,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text('Connecter maintenant', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String icon, String value, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.blanc,
          border: Border.all(color: const Color(0xFFEEEEEE)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 1),
            Text(label, style: const TextStyle(color: AppColors.gris, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}
