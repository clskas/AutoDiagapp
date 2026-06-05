class SensorReading {
  final String pid;
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final String severity;

  const SensorReading({
    required this.pid,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    this.severity = 'g',
  });

  double get normalizedValue => ((value - min) / (max - min)).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
    'pid': pid,
    'label': label,
    'value': value,
    'min': min,
    'max': max,
    'unit': unit,
    'severity': severity,
  };
}
