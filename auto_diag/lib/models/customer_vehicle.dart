class CustomerVehicle {
  final int id;
  final int? customerId;
  final String customerName;
  final String make;
  final String model;
  final int year;
  final String plate;
  final int mileage;
  final int healthScore;
  final DateTime? lastSessionAt;

  const CustomerVehicle({
    required this.id,
    this.customerId,
    this.customerName = '',
    required this.make,
    required this.model,
    this.year = 2010,
    this.plate = '',
    this.mileage = 0,
    this.healthScore = 85,
    this.lastSessionAt,
  });

  String get shortName => '$make $model';

  factory CustomerVehicle.fromJson(Map<String, dynamic> j) => CustomerVehicle(
        id: j['id'] as int,
        customerId: j['customer_id'] as int?,
        customerName: j['customer_name'] as String? ?? '',
        make: j['make'] as String? ?? '',
        model: j['model'] as String? ?? '',
        year: j['year'] as int? ?? 2010,
        plate: j['plate'] as String? ?? '',
        mileage: j['mileage'] as int? ?? 0,
        healthScore: j['health_score'] as int? ?? 85,
        lastSessionAt: j['last_session_at'] != null
            ? DateTime.tryParse(j['last_session_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer_id': customerId,
        'customer_name': customerName,
        'make': make,
        'model': model,
        'year': year,
        'plate': plate,
        'mileage': mileage,
        'health_score': healthScore,
        'last_session_at': lastSessionAt?.toIso8601String(),
      };
}

class DiagnosticRecord {
  final int id;
  final int vehicleId;
  final DateTime startedAt;
  final List<String> dtcCodes;
  final Map<String, double> sensors;
  final int healthScore;
  final String notes;

  const DiagnosticRecord({
    required this.id,
    required this.vehicleId,
    required this.startedAt,
    this.dtcCodes = const [],
    this.sensors = const {},
    this.healthScore = 0,
    this.notes = '',
  });

  factory DiagnosticRecord.fromJson(Map<String, dynamic> j) {
    final sensorsRaw = j['sensor_snapshots'];
    final sensors = <String, double>{};
    if (sensorsRaw is Map) {
      sensorsRaw.forEach((k, v) {
        if (v is num) sensors[k.toString()] = v.toDouble();
      });
    }
    final dtcs = (j['dtc_codes'] as List?)?.map((e) => e.toString()).toList() ?? [];
    return DiagnosticRecord(
      id: j['id'] as int,
      vehicleId: j['vehicle_id'] as int,
      startedAt: DateTime.parse(j['started_at'] as String),
      dtcCodes: dtcs,
      sensors: sensors,
      healthScore: j['health_score'] as int? ?? 0,
      notes: j['notes'] as String? ?? '',
    );
  }
}
