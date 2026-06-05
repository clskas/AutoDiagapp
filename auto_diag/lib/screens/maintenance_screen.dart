import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/maintenance_provider.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/badge.dart' as b;

class MaintenanceScreen extends StatelessWidget {
  final void Function(String) go;

  const MaintenanceScreen({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final maint = context.watch<MaintenanceProvider>();
    final vehicle = context.watch<VehicleProvider>();
    final mileage = vehicle.activeVehicle?.mileage ?? 143000;

    final overdue = maint.tasks.where((t) => t.getStatus(mileage) == 'overdue').toList();
    final urgent = maint.tasks.where((t) => t.getStatus(mileage) == 'urgent').toList();
    final upcoming = maint.tasks.where((t) => t.getStatus(mileage) == 'soon').toList();
    final ok = maint.tasks.where((t) => t.getStatus(mileage) == 'ok').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Entretien', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => go('health'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            onPressed: () => maint.resetToDefaults(mileage),
            tooltip: 'Réinitialiser',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader('KILOMÉTRAGE ACTUEL'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.blanc,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Row(
              children: [
                const Icon(Icons.speed, color: AppColors.bleu, size: 20),
                const SizedBox(width: 8),
                Text('${mileage.toStringAsFixed(0)} km',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.noir)),
                const Spacer(),
                Text('${maint.urgentCount} urgence${maint.urgentCount > 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 11, color: maint.urgentCount > 0 ? AppColors.rouge : AppColors.vert,
                    fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (overdue.isNotEmpty) ...[
            _sectionHeader('EN RETARD', color: AppColors.rouge),
            const SizedBox(height: 6),
            ...overdue.map((t) => _taskTile(t, mileage, maint, vehicle)),
            const SizedBox(height: 16),
          ],

          if (urgent.isNotEmpty) ...[
            _sectionHeader('BIENTÔT', color: AppColors.orange),
            const SizedBox(height: 6),
            ...urgent.map((t) => _taskTile(t, mileage, maint, vehicle)),
            const SizedBox(height: 16),
          ],

          if (upcoming.isNotEmpty) ...[
            _sectionHeader('PRÉVU', color: AppColors.bleu),
            const SizedBox(height: 6),
            ...upcoming.map((t) => _taskTile(t, mileage, maint, vehicle)),
            const SizedBox(height: 16),
          ],

          if (ok.isNotEmpty) ...[
            _sectionHeader('À JOUR', color: AppColors.vert),
            const SizedBox(height: 6),
            ...ok.map((t) => _taskTile(t, mileage, maint, vehicle)),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String text, {Color color = AppColors.vert}) {
    return Text(text,
      style: TextStyle(
        color: color,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ));
  }

  Widget _taskTile(task, int mileage, MaintenanceProvider maint, VehicleProvider vehicle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: AppColors.gcl,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Text(task.icon, style: const TextStyle(fontSize: 16))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.label,
                  style: const TextStyle(color: AppColors.noir, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 1),
                Text(task.formatRemaining(mileage),
                  style: TextStyle(
                    color: task.getStatus(mileage) == 'overdue' ? AppColors.rouge :
                           task.getStatus(mileage) == 'urgent' ? AppColors.orange : AppColors.gris,
                    fontSize: 10)),
                const SizedBox(height: 1),
                Text('Tous les ${task.intervalKm} km',
                  style: const TextStyle(color: AppColors.gris, fontSize: 8)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              b.AppBadge(text: task.getStatusLabel(mileage), variant: task.getStatusVariant(mileage)),
              const SizedBox(height: 4),
              SizedBox(
                height: 24,
                child: TextButton(
                  onPressed: () => maint.markDone(task.id, mileage),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    foregroundColor: AppColors.vert,
                    backgroundColor: AppColors.vertL,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text('Fait ✓', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
