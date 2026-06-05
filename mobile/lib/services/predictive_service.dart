import 'dart:math';
import 'package:collection/collection.dart';

class SensorTimeSeries {
  final String pid;
  final String label;
  final List<double> values;
  final List<DateTime> timestamps;
  final double min;
  final double max;
  final String unit;
  final double warningThreshold;
  final double criticalThreshold;
  final bool higherIsWorse;

  SensorTimeSeries({
    required this.pid,
    required this.label,
    this.values = const [],
    this.timestamps = const [],
    this.min = 0,
    this.max = 100,
    this.unit = '',
    this.warningThreshold = 0.8,
    this.criticalThreshold = 0.95,
    this.higherIsWorse = true,
  });

  double get latest => values.isEmpty ? 0 : values.last;
  double get mean => values.isEmpty ? 0 : values.sum / values.length;

  double get stdDev {
    if (values.length < 2) return 0;
    final m = mean;
    return sqrt(values.map((v) => pow(v - m, 2)).sum / (values.length - 1));
  }

  double get zScore => stdDev == 0 ? 0 : (latest - mean) / stdDev;

  double get rateOfChange {
    if (values.length < 2) return 0;
    return values.last - values[values.length - 2];
  }

  double get recentTrend {
    if (values.length < 5) return 0;
    final recent = values.sublist(values.length - 5);
    return recent.last - recent.first;
  }

  bool get isAnomalous => zScore.abs() > 2.5;

  double get normalizedValue {
    return ((latest - min) / (max - min)).clamp(0.0, 1.0);
  }

  double get severityScore {
    final norm = normalizedValue;
    if (higherIsWorse) {
      if (norm >= criticalThreshold) return 1.0;
      if (norm >= warningThreshold) return 0.6;
      return 0.2;
    } else {
      if (norm <= 1 - criticalThreshold) return 1.0;
      if (norm <= 1 - warningThreshold) return 0.6;
      return 0.2;
    }
  }
}

class PredictiveFailure {
  final String id;
  final String title;
  final String description;
  final String icon;
  final double probability;
  final int estimatedDays;
  final String severity;
  final String relatedPid;
  final String recommendation;

  const PredictiveFailure({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.probability,
    required this.estimatedDays,
    required this.severity,
    this.relatedPid = '',
    this.recommendation = 'Consultez un mécanicien',
  });
}

class PredictiveService {
  final Map<String, SensorTimeSeries> _timeSeries = {};
  final int _maxPoints = 100;

  void recordReading(String pid, String label, double value, double min, double max, String unit,
      {double warningThreshold = 0.8, double criticalThreshold = 0.95, bool higherIsWorse = true}) {
    final series = _timeSeries.putIfAbsent(pid, () => SensorTimeSeries(
      pid: pid, label: label, min: min, max: max, unit: unit,
      warningThreshold: warningThreshold, criticalThreshold: criticalThreshold,
      higherIsWorse: higherIsWorse,
    ));
    final values = [...series.values, value];
    final timestamps = [...series.timestamps, DateTime.now()];
    if (values.length > _maxPoints) {
      _timeSeries[pid] = SensorTimeSeries(
        pid: pid, label: label,
        values: values.sublist(values.length - _maxPoints),
        timestamps: timestamps.sublist(timestamps.length - _maxPoints),
        min: min, max: max, unit: unit,
        warningThreshold: warningThreshold, criticalThreshold: criticalThreshold,
        higherIsWorse: higherIsWorse,
      );
    } else {
      _timeSeries[pid] = SensorTimeSeries(
        pid: pid, label: label,
        values: values, timestamps: timestamps,
        min: min, max: max, unit: unit,
        warningThreshold: warningThreshold, criticalThreshold: criticalThreshold,
        higherIsWorse: higherIsWorse,
      );
    }
  }

  SensorTimeSeries? getSeries(String pid) => _timeSeries[pid];

  List<PredictiveFailure> analyze() {
    final failures = <PredictiveFailure>[];

    final rpm = _timeSeries['rpm'];
    final temp = _timeSeries['temp'];
    final bat = _timeSeries['battery'];
    final fuel = _timeSeries['fuel'];
    final load = _timeSeries['load'];

    if (rpm != null && rpm.values.length > 10) {
      if (rpm.isAnomalous && rpm.latest > 6000) {
        failures.add(const PredictiveFailure(
          id: 'rpm_spike',
          title: 'Régime moteur anormalement élevé',
          description: 'Détection de pics de régime répétés. Usure prématurée du moteur possible.',
          icon: '⚡',
          probability: 0.72,
          estimatedDays: 45,
          severity: 'o',
          relatedPid: '0x0C',
          recommendation: 'Vérifier le système d\'alimentation et d\'allumage',
        ));
      }
      if (rpm.recentTrend > 300 && rpm.values.length > 20) {
        failures.add(const PredictiveFailure(
          id: 'rpm_trend_up',
          title: 'Hausse progressive du régime de ralenti',
          description: 'Le régime de ralenti augmente. Indique une possible fuite d\'air ou un capteur IAC défaillant.',
          icon: '📈',
          probability: 0.58,
          estimatedDays: 60,
          severity: 'b',
          relatedPid: '0x0C',
          recommendation: 'Nettoyer le corps de papillon et vérifier le capteur IAC',
        ));
      }
    }

    if (temp != null && temp.values.length > 10) {
      if (temp.isAnomalous && temp.latest > 100) {
        failures.add(PredictiveFailure(
          id: 'temp_high',
          title: 'Température moteur anormale',
          description: 'La température du liquide de refroidissement dépasse les seuils normaux à plusieurs reprises.',
          icon: '🌡',
          probability: 0.81,
          estimatedDays: 14,
          severity: 'r',
          relatedPid: '0x05',
          recommendation: 'Vérifier le niveau de liquide de refroidissement, le thermostat et le radiateur',
        ));
      }
      if (temp.recentTrend > 15 && temp.values.length > 20) {
        failures.add(const PredictiveFailure(
          id: 'temp_trend_up',
          title: 'Surchauffe progressive détectée',
          description: 'La température augmente graduellement. Le système de refroidissement perd en efficacité.',
          icon: '🔥',
          probability: 0.63,
          estimatedDays: 30,
          severity: 'o',
          relatedPid: '0x05',
          recommendation: 'Vérifier le ventilateur de radiateur et la pompe à eau',
        ));
      }
    }

    if (bat != null && bat.values.length > 10) {
      if (bat.isAnomalous && bat.latest < 12.0) {
        failures.add(PredictiveFailure(
          id: 'battery_low',
          title: 'Tension batterie insuffisante',
          description: 'La tension batterie est anormalement basse. Risque de panne de démarrage.',
          icon: '🔋',
          probability: 0.76,
          estimatedDays: 21,
          severity: 'r',
          relatedPid: '0x42',
          recommendation: 'Tester la batterie et l\'alternateur. Remplacer si nécessaire.',
        ));
      }
      if (bat.recentTrend < -0.5 && bat.values.length > 15) {
        failures.add(const PredictiveFailure(
          id: 'alternator_warning',
          title: 'Alternateur en faiblesse',
          description: 'La tension batterie diminue progressivement. L\'alternateur pourrait être défaillant.',
          icon: '🔌',
          probability: 0.55,
          estimatedDays: 60,
          severity: 'o',
          relatedPid: '0x42',
          recommendation: 'Faire tester l\'alternateur chez un électricien auto',
        ));
      }
    }

    if (fuel != null && fuel.values.length > 10) {
      if (fuel.recentTrend < -20 && fuel.values.length > 15) {
        failures.add(const PredictiveFailure(
          id: 'fuel_consumption',
          title: 'Consommation carburant en hausse',
          description: 'La consommation augmente anormalement. Indique un problème moteur ou transmission.',
          icon: '⛽',
          probability: 0.60,
          estimatedDays: 45,
          severity: 'o',
          relatedPid: '0x2F',
          recommendation: 'Vérifier les injecteurs, le filtre à air et la pression des pneus',
        ));
      }
    }

    if (load != null && load.values.length > 15) {
      if (load.isAnomalous && load.latest > 85) {
        failures.add(const PredictiveFailure(
          id: 'engine_load',
          title: 'Charge moteur excessive',
          description: 'Le moteur travaille anormalement. Possible problème de transmission ou frein bloqué.',
          icon: '🏋️',
          probability: 0.52,
          estimatedDays: 35,
          severity: 'b',
          relatedPid: '0x04',
          recommendation: 'Vérifier les freins et la transmission',
        ));
      }
    }

    failures.sort((a, b) => (b.probability * (b.severity == 'r' ? 2 : b.severity == 'o' ? 1.5 : 1))
        .compareTo(a.probability * (a.severity == 'r' ? 2 : a.severity == 'o' ? 1.5 : 1)));

    return failures;
  }

  int get predictiveScore {
    final failures = analyze();
    if (failures.isEmpty) return 92;
    final maxRisk = failures.map((f) {
      var risk = f.probability;
      if (f.severity == 'r') risk *= 2;
      if (f.severity == 'o') risk *= 1.5;
      return risk;
    }).reduce(max);
    final score = (100 - (maxRisk * 40)).round();
    return score.clamp(15, 100);
  }

  int get daysToNextPredictedFailure {
    final failures = analyze();
    if (failures.isEmpty) return 365;
    return failures.map((f) => f.estimatedDays).reduce(min);
  }

  void clear() {
    _timeSeries.clear();
  }
}
