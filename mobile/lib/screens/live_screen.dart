import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_bar.dart';
import '../widgets/top_bar.dart';
import '../widgets/nav_bar.dart';
import '../widgets/gauge_arc.dart';
import '../widgets/card.dart';
import '../widgets/section_label.dart';
import '../widgets/badge.dart' as b;
import '../providers/obd_provider.dart';
import '../providers/translation_provider.dart';
import '../providers/storage_provider.dart';
import '../providers/vehicle_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dtc_provider.dart';
import '../providers/mechanic_dossier_provider.dart';
import '../models/sensor_reading.dart';

class LiveScreen extends StatefulWidget {
  final void Function(String) go;

  const LiveScreen({super.key, required this.go});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {

  Color _colorForSeverity(String sev) {
    switch (sev) {
      case 'r': return AppColors.rouge;
      case 'o': return AppColors.orange;
      default: return AppColors.vert;
    }
  }

  static const _allGaugeKeys = ['rpm', 'speed', 'temp', 'battery', 'fuel', 'load'];
  static const _driverGaugeKeys = ['temp', 'battery', 'speed', 'fuel'];

  @override
  Widget build(BuildContext context) {
    final obd = context.watch<ObdProvider>();
    final tp = context.watch<TranslationProvider>();
    final sp = context.watch<StorageProvider>();
    final vehicle = context.watch<VehicleProvider>();
    final auth = context.watch<AuthProvider>();
    final isPro = auth.isMechanic;
    final visibleKeys = isPro
        ? sp.gaugeKeys.where(_allGaugeKeys.contains).toList()
        : _driverGaugeKeys.where((k) => obd.sensorData.containsKey(k) || _allGaugeKeys.contains(k)).toList();

    return Column(
      children: [
        const StatusBar(),
        TopBar(title: tp.tr('live.title'), subtitle: tp.tr('live.subtitle'), go: widget.go),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: ListView(
              children: [
                Row(
                  children: [
                    SectionLabel(text: isPro ? 'Jauges affichées' : 'Mode simple'),
                    const Spacer(),
                    if (isPro)
                      TextButton(
                        onPressed: () => _showGaugePicker(context, sp),
                        child: const Text('Personnaliser', style: TextStyle(fontSize: 9)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (obd.hasSensorData)
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 7,
                    crossAxisSpacing: 7,
                    childAspectRatio: 0.85,
                    children: visibleKeys
                        .map((k) => _gaugeFromReading(obd.sensorData[k]))
                        .toList(),
                  )
                else
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Text(tp.tr('live.no_data'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.gris, fontSize: 11)),
                    ),
                  ),
                const SizedBox(height: 10),
                CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SectionLabel(text: tp.tr('live.advanced')),
                          const Spacer(),
                          if (isPro)
                            b.AppBadge(text: 'Pro', variant: 'b'),
                          const SizedBox(width: 4),
                          Text(tp.tr('live.mechanic_mode'),
                            style: const TextStyle(color: AppColors.bleu, fontSize: 8, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      if (!isPro)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text('Compte mécanicien requis pour les outils avancés.',
                            style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                        )
                      else if (obd.hasSensorData) ...[
                        _paramRow(tp.tr('live.engine_load'), '${obd.sensorData['load']?.value.toStringAsFixed(0) ?? '--'}%', obd.sensorData['load']?.severity ?? 'g'),
                        _paramRow(tp.tr('live.rpm'), '${obd.sensorData['rpm']?.value.toStringAsFixed(0) ?? '--'} tr/min', obd.sensorData['rpm']?.severity ?? 'g'),
                        _paramRow(tp.tr('live.temperature'), '${obd.sensorData['temp']?.value.toStringAsFixed(1) ?? '--'}°C', obd.sensorData['temp']?.severity ?? 'g'),
                        _paramRow(tp.tr('live.battery'), '${obd.sensorData['battery']?.value.toStringAsFixed(2) ?? '--'}V', obd.sensorData['battery']?.severity ?? 'g'),
                        _paramRow(tp.tr('live.fuel_level'), '${obd.sensorData['fuel']?.value.toStringAsFixed(0) ?? '--'}%', obd.sensorData['fuel']?.severity ?? 'g'),
                        _paramRow(tp.tr('live.speed'), '${obd.sensorData['speed']?.value.toStringAsFixed(0) ?? '--'} km/h', 'g', isLast: true),
                      ] else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(tp.tr('live.no_advanced'),
                            style: const TextStyle(color: AppColors.gris, fontSize: 9)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: obd.liveDataActive ? obd.stopLiveData : obd.startLiveData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: obd.liveDataActive ? AppColors.rouge : AppColors.vert,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        child: Text(
                          obd.liveDataActive ? tp.tr('live.stop') : tp.tr('live.start'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isPro
                            ? () async {
                                final vid = vehicle.activeVehicle?.id ?? 'default';
                                if (obd.isRecordingSession) {
                                  await obd.stopSessionRecording();
                                  if (auth.isMechanic && context.mounted) {
                                    await _saveToDossier(context, vehicle, obd);
                                  }
                                } else {
                                  await obd.startSessionRecording(vid);
                                }
                                setState(() {});
                              }
                            : null,
                        child: Text(
                          obd.isRecordingSession ? 'Arrêter session' : 'Enregistrer session',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        NavBar(active: 'live', go: widget.go),
      ],
    );
  }

  Future<void> _saveToDossier(BuildContext context, VehicleProvider vehicle, ObdProvider obd) async {
    final dossier = context.read<MechanicDossierProvider>();
    final dtc = context.read<DtcProvider>();
    final sensors = obd.sensorData.map((k, v) => MapEntry(k, v.value));
    final score = vehicle.healthScoreFromSensors(sensors);
    if (dossier.vehicles.isEmpty) {
      await dossier.addVehicle(
        make: vehicle.activeVehicle?.make ?? 'Inconnu',
        model: vehicle.activeVehicle?.model ?? '',
        customerName: 'Client session',
        plate: vehicle.activeVehicle?.licensePlate ?? '',
      );
    }
    final target = dossier.vehicles.isNotEmpty ? dossier.vehicles.first.id : 0;
    if (target > 0) {
      await dossier.saveCurrentDiagnostic(
        vehicleId: target,
        dtcCodes: dtc.activeCodes.map((c) => c.code).toList(),
        sensors: sensors,
        healthScore: score,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Diagnostic enregistré dans le dossier client'), duration: Duration(seconds: 2)),
        );
      }
    }
  }

  void _showGaugePicker(BuildContext context, StorageProvider sp) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _allGaugeKeys.map((k) {
            final selected = sp.gaugeKeys.contains(k);
            return CheckboxListTile(
              title: Text(k.toUpperCase(), style: const TextStyle(fontSize: 11)),
              value: selected,
              onChanged: (_) => sp.toggleGauge(k),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _gaugeFromReading(SensorReading? r) {
    if (r == null) {
      return Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: AppColors.blanc,
          border: Border.all(color: const Color(0xFFEEEEEE)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(child: Text('--', style: TextStyle(color: AppColors.gris, fontSize: 9))),
      );
    }
    final color = _colorForSeverity(r.severity);
    final displayVal = r.value == r.value.roundToDouble() ? '${r.value.round()}' : r.value.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        border: Border.all(color: const Color(0xFFEEEEEE)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GaugeArc(value: r.value, max: r.max, color: color, size: 58),
          const SizedBox(height: 2),
          Text(r.label, style: const TextStyle(color: AppColors.gris, fontSize: 9)),
          Text(displayVal,
            style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
          Text(r.unit, style: const TextStyle(color: AppColors.gris, fontSize: 8)),
        ],
      ),
    );
  }

  Widget _paramRow(String label, String value, String variant, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.gris, fontSize: 10)),
          b.AppBadge(text: value, variant: variant),
        ],
      ),
    );
  }
}
