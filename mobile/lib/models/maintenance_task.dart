class MaintenanceTask {
  final String id;
  final String label;
  final String icon;
  final int intervalKm;
  int lastDoneKm;
  final String category;

  MaintenanceTask({
    required this.id,
    required this.label,
    required this.icon,
    required this.intervalKm,
    this.lastDoneKm = 0,
    this.category = 'général',
  });

  int get dueKm => lastDoneKm + intervalKm;

  int kmUntilDue(int currentMileage) => dueKm - currentMileage;

  String getStatus(int currentMileage) {
    final remaining = kmUntilDue(currentMileage);
    if (remaining <= 0) return 'overdue';
    if (remaining <= intervalKm * 0.1) return 'urgent';
    if (remaining <= intervalKm * 0.3) return 'soon';
    return 'ok';
  }

  String getStatusLabel(int currentMileage) {
    switch (getStatus(currentMileage)) {
      case 'overdue': return 'En retard';
      case 'urgent': return 'Bientôt';
      case 'soon': return 'Prévu';
      default: return 'OK';
    }
  }

  String getStatusVariant(int currentMileage) {
    switch (getStatus(currentMileage)) {
      case 'overdue': return 'r';
      case 'urgent': return 'o';
      case 'soon': return 'b';
      default: return 'g';
    }
  }

  String formatRemaining(int currentMileage) {
    final remaining = kmUntilDue(currentMileage);
    if (remaining <= 0) return '${(-remaining).toStringAsFixed(0)} km dépassés';
    if (remaining >= 1000) {
      return '${(remaining / 1000).toStringAsFixed(remaining >= 10000 ? 0 : 1)} ${remaining >= 10000 ? 'k' : 'k'} km restants';
    }
    return '$remaining km restants';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'icon': icon,
    'intervalKm': intervalKm,
    'lastDoneKm': lastDoneKm,
    'category': category,
  };

  factory MaintenanceTask.fromJson(Map<String, dynamic> json) => MaintenanceTask(
    id: json['id'] as String,
    label: json['label'] as String,
    icon: json['icon'] as String,
    intervalKm: json['intervalKm'] as int,
    lastDoneKm: json['lastDoneKm'] as int? ?? 0,
    category: json['category'] as String? ?? 'général',
  );

  MaintenanceTask copyWith({int? lastDoneKm}) => MaintenanceTask(
    id: id, label: label, icon: icon,
    intervalKm: intervalKm,
    lastDoneKm: lastDoneKm ?? this.lastDoneKm,
    category: category,
  );

  static List<MaintenanceTask> defaults(int initialMileage) => [
    MaintenanceTask(id: 'oil', label: 'Vidange huile', icon: '🛢', intervalKm: 10000,
      lastDoneKm: initialMileage - 3200, category: 'moteur'),
    MaintenanceTask(id: 'air_filter', label: 'Filtre à air', icon: '🌀', intervalKm: 20000,
      lastDoneKm: initialMileage - 8500, category: 'moteur'),
    MaintenanceTask(id: 'cabin_filter', label: 'Filtre habitacle', icon: '🌬', intervalKm: 15000,
      lastDoneKm: initialMileage - 5000, category: 'confort'),
    MaintenanceTask(id: 'spark_plugs', label: 'Bougies d\'allumage', icon: '⚡', intervalKm: 30000,
      lastDoneKm: initialMileage - 5000, category: 'moteur'),
    MaintenanceTask(id: 'timing_belt', label: 'Courroie distribution', icon: '⚙️', intervalKm: 60000,
      lastDoneKm: initialMileage - 22000, category: 'moteur'),
    MaintenanceTask(id: 'brake_fluid', label: 'Liquide de frein', icon: '🛞', intervalKm: 40000,
      lastDoneKm: initialMileage - 5000, category: 'freinage'),
    MaintenanceTask(id: 'coolant', label: 'Liquide refroidissement', icon: '🌡', intervalKm: 40000,
      lastDoneKm: initialMileage - 10000, category: 'moteur'),
    MaintenanceTask(id: 'tires', label: 'Rotation pneus', icon: '🔄', intervalKm: 15000,
      lastDoneKm: initialMileage - 8000, category: 'train roulant'),
  ];
}
