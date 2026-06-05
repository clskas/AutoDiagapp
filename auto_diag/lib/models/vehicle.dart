class Vehicle {
  final String id;
  final String make;
  final String model;
  final int year;
  final String licensePlate;
  final int mileage;
  final String? vin;

  const Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.licensePlate,
    this.mileage = 0,
    this.vin,
  });

  String get displayName => '$make $model $year';
  String get shortName => '$make $model';

  Map<String, dynamic> toJson() => {
    'id': id,
    'make': make,
    'model': model,
    'year': year,
    'licensePlate': licensePlate,
    'mileage': mileage,
    'vin': vin,
  };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
    id: json['id'] as String,
    make: json['make'] as String,
    model: json['model'] as String,
    year: json['year'] as int,
    licensePlate: json['licensePlate'] as String,
    mileage: json['mileage'] as int? ?? 0,
    vin: json['vin'] as String?,
  );

  static const sample = Vehicle(
    id: 'v1',
    make: 'Toyota',
    model: 'Corolla',
    year: 2012,
    licensePlate: 'AB-123-CD',
    mileage: 143000,
    vin: 'JTDBR32E4CJ012345',
  );
}
