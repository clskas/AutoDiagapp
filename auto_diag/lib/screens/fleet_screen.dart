import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/card.dart';
import '../widgets/section_label.dart';
import '../widgets/progress_bar.dart';
import '../widgets/score_ring.dart';
import '../widgets/badge.dart' as b;
import '../providers/vehicle_provider.dart';
import '../providers/predictive_provider.dart';
import '../providers/fleet_alert_provider.dart';
import '../providers/auth_provider.dart';
import '../services/pdf_service.dart';
import '../models/vehicle.dart';
import '../providers/translation_provider.dart';
import '../widgets/access_denied.dart';

class FleetScreen extends StatefulWidget {
  final void Function(String) go;

  const FleetScreen({super.key, required this.go});

  @override
  State<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends State<FleetScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FleetAlertProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vp = context.watch<VehicleProvider>();
    final pred = context.watch<PredictiveProvider>();
    final alerts = context.watch<FleetAlertProvider>();
    final auth = context.watch<AuthProvider>();
    final tp = context.watch<TranslationProvider>();
    final vehicles = vp.vehicles;

    final displayVehicles = vehicles.isNotEmpty ? vehicles : _sampleVehicles;
    final avgScore = displayVehicles.fold(0, (sum, v) => sum + _scoreOf(v)) ~/ displayVehicles.length;
    final totalAlerts = alerts.unreadCount > 0 ? alerts.unreadCount : displayVehicles.fold(0, (sum, v) => sum + _alertsOf(v));
    final totalDtcs = displayVehicles.fold(0, (sum, v) => sum + _dtcsOf(v));
    final maintenanceDue = displayVehicles.where((v) => _scoreOf(v) < 60).length;

    if (!auth.isFleetManager) {
      return Column(
        children: [
          const StatusBar(),
          TopBar(title: tp.tr('fleet.title'), go: widget.go),
          Expanded(
            child: AccessDenied(
              title: 'Gestion de flotte',
              message: 'Le tableau de bord flotte est réservé aux comptes Gestionnaire flotte.',
              onBack: () => widget.go('home'),
            ),
          ),
          NavBar(active: 'home', go: widget.go),
        ],
      );
    }

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('fleet.title'), subtitle: '${displayVehicles.length} ${tp.tr('fleet.vehicles')} · $totalAlerts ${tp.tr('fleet.alerts')}', go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                CardWidget(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel(text: 'Alertes flotte'),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            FilterChip(
                              label: const Text('Non lues', style: TextStyle(fontSize: 9)),
                              selected: alerts.unreadOnly,
                              onSelected: alerts.setUnreadOnly,
                            ),
                            const SizedBox(width: 4),
                            FilterChip(
                              label: const Text('Critiques', style: TextStyle(fontSize: 9)),
                              selected: alerts.severityFilter == 'r',
                              onSelected: (v) => alerts.setSeverityFilter(v ? 'r' : null),
                            ),
                          ],
                        ),
                        if (alerts.loading)
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        else if (alerts.alerts.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text('Aucune alerte', style: TextStyle(color: AppColors.gris, fontSize: 9)),
                          )
                        else
                          ...alerts.alerts.take(10).map((a) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(a.title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                            subtitle: Text(a.body, style: const TextStyle(fontSize: 8, color: AppColors.gris)),
                            trailing: b.AppBadge(text: a.severity == 'r' ? 'Critique' : 'Alerte', variant: a.severity),
                            onTap: () => alerts.markRead(a.id),
                          )),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: CardWidget(padding: const EdgeInsets.all(12), child: Column(
                        children: [
                          SizedBox(
                            width: 48, height: 48,
                            child: ScoreRing(value: avgScore, size: 48, strokeWidth: 4, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(tp.tr('fleet.avg_score'), style: TextStyle(color: AppColors.gris, fontSize: 8)),
                        ],
                      )),
                    ),
                    const SizedBox(width: 7),
                    Expanded(child: _statCard('${displayVehicles.length}', tp.tr('fleet.vehicle_label'), Icons.directions_car, AppColors.bleu)),
                    const SizedBox(width: 7),
                    Expanded(child: _statCard('$totalAlerts', tp.tr('fleet.alert_label'), Icons.warning_amber, totalAlerts > 0 ? AppColors.rouge : AppColors.vert)),
                    const SizedBox(width: 7),
                    Expanded(child: _statCard('$maintenanceDue', tp.tr('fleet.maintenance_label'), Icons.build, maintenanceDue > 0 ? AppColors.orange : AppColors.vert)),
                  ],
                ),
                const SizedBox(height: 8),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(text: tp.tr('fleet.fleet_overview')),
                      ...displayVehicles.asMap().entries.map((entry) {
                        final i = entry.key;
                        final v = entry.value;
                        final score = _scoreOf(v);
                        final alertCount = _alertsOf(v);
                        final dtcCount = _dtcsOf(v);
                        final color = _colorOf(v);
                        final initials = v.make.isNotEmpty && v.model.isNotEmpty
                          ? '${v.make[0]}${v.model[0]}'.toUpperCase()
                          : v.licensePlate.isNotEmpty
                            ? v.licensePlate.length >= 2 ? v.licensePlate.substring(0, 2) : v.licensePlate
                            : 'NA';

                        return GestureDetector(
                          onTap: () => widget.go('vehicle'),
                          child: _vehicleRow(
                            initials, v, score, color, alertCount, dtcCount,
                            i == displayVehicles.length - 1),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(text: tp.tr('fleet.overview')),
                      const SizedBox(height: 4),
                      _insightRow('🛡️', tp.tr('fleet.insight_health'), '$avgScore/100', avgScore > 70 ? AppColors.vert : AppColors.orange),
                      _insightRow('🔧', tp.tr('fleet.insight_maintenance'), '$maintenanceDue', maintenanceDue > 0 ? AppColors.orange : AppColors.vert),
                      _insightRow('⚠️', tp.tr('fleet.insight_dtc'), '$totalDtcs', totalDtcs > 0 ? AppColors.rouge : AppColors.vert),
                      _insightRow('📊', tp.tr('fleet.insight_mileage'), '${(_avgMileage(displayVehicles) / 1000).round()}k km', AppColors.bleu),
                      _insightRow(
                        '🤖',
                        tp.tr('fleet.insight_risk'),
                        pred.predictiveScore > 75 ? tp.tr('fleet.risk_low') : pred.predictiveScore > 50 ? tp.tr('fleet.risk_moderate') : tp.tr('fleet.risk_high'),
                        pred.predictiveScore > 75 ? AppColors.vert : pred.predictiveScore > 50 ? AppColors.orange : AppColors.rouge,
                        true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final pdf = context.read<PdfService>();
                      final scores = {for (final v in displayVehicles) v.id: _scoreOf(v)};
                      final alertMap = {for (final v in displayVehicles) v.id: _alertsOf(v)};
                      final file = await pdf.generateFleetReport(
                        vehicles: displayVehicles,
                        scores: scores,
                        alerts: alertMap,
                        date: DateTime.now(),
                      );
                      await pdf.shareReport(file);
                    },
                    icon: const Icon(Icons.picture_as_pdf, size: 14),
                    label: Text(tp.tr('fleet.pdf_report'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vert,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
                if (auth.isMechanic) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => widget.go('garage'),
                      icon: const Icon(Icons.build, size: 14),
                      label: const Text('Dossiers clients', style: TextStyle(fontSize: 10)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.orange,
                        side: const BorderSide(color: AppColors.orange),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        NavBar(active: 'fleet', go: widget.go),
      ],
    );
  }

  int _avgMileage(List<Vehicle> vehicles) {
    if (vehicles.isEmpty) return 0;
    return vehicles.fold(0, (sum, v) => sum + v.mileage) ~/ vehicles.length;
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 2),
          Text(value,
            style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700)),
          Text(label,
            style: const TextStyle(color: AppColors.gris, fontSize: 7)),
        ],
      ),
    );
  }

  Widget _vehicleRow(String initials, Vehicle v, int score, Color color, int alerts, int dtcCount, bool isLast) {
    final scoreColor = score < 60 ? AppColors.rouge : score < 75 ? AppColors.orange : AppColors.vert;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.13),
            ),
            child: Center(
              child: Text(initials,
                style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.shortName,
                  style: const TextStyle(color: AppColors.noir, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                SizedBox(
                  width: 120,
                  child: ProgBar(value: score.toDouble(), max: 100, color: scoreColor, height: 4),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              b.AppBadge(text: '$score/100', variant: score < 60 ? 'r' : score < 75 ? 'o' : 'g'),
              if (alerts > 0)
                Text('🔔$alerts', style: const TextStyle(color: AppColors.orange, fontSize: 8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _insightRow(String icon, String label, String value, Color color, [bool isLast = false]) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.noir, fontSize: 10))),
          Text(value, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  static const _sampleVehicles = [
    Vehicle(id: 'v1', make: 'Toyota', model: 'Corolla', year: 2012, licensePlate: 'AB-123-CD', mileage: 143000),
    Vehicle(id: 'v2', make: 'Peugeot', model: '308', year: 2015, licensePlate: 'CD-456-EF', mileage: 98000),
    Vehicle(id: 'v3', make: 'Renault', model: 'Duster', year: 2018, licensePlate: 'EF-789-GH', mileage: 52000),
    Vehicle(id: 'v4', make: 'Honda', model: 'HR-V', year: 2019, licensePlate: 'GH-012-IJ', mileage: 41000),
    Vehicle(id: 'v5', make: 'Toyota', model: 'HiLux', year: 2010, licensePlate: 'IJ-345-KL', mileage: 215000),
  ];

  static const _sampleScores = {'v1': 72, 'v2': 88, 'v3': 91, 'v4': 45, 'v5': 61};
  static const _sampleAlerts = {'v1': 2, 'v2': 0, 'v3': 0, 'v4': 3, 'v5': 1};
  static const _sampleDtcs = {'v1': 1, 'v2': 0, 'v3': 0, 'v4': 2, 'v5': 1};
  static const _sampleColors = {
    'v1': Color(0xFF155FA5), 'v2': Color(0xFF0A6E2A), 'v3': Color(0xFF3B6D11),
    'v4': Color(0xFFE87A1A), 'v5': Color(0xFF993556),
  };

  int _scoreOf(Vehicle v) => _sampleScores[v.id] ?? 72;
  int _alertsOf(Vehicle v) => _sampleAlerts[v.id] ?? 0;
  int _dtcsOf(Vehicle v) => _sampleDtcs[v.id] ?? 0;
  Color _colorOf(Vehicle v) => _sampleColors[v.id] ?? AppColors.bleu;
}
