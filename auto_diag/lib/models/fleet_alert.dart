class FleetAlert {
  final int id;
  final int vehicleId;
  final String alertType;
  final String title;
  final String body;
  final String severity;
  final bool read;
  final DateTime createdAt;

  const FleetAlert({
    required this.id,
    required this.vehicleId,
    required this.alertType,
    required this.title,
    required this.body,
    required this.severity,
    required this.read,
    required this.createdAt,
  });

  factory FleetAlert.fromJson(Map<String, dynamic> j) => FleetAlert(
        id: j['id'] as int,
        vehicleId: j['vehicle_id'] as int,
        alertType: j['alert_type'] as String? ?? 'dtc',
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        severity: j['severity'] as String? ?? 'o',
        read: j['read'] as bool? ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
