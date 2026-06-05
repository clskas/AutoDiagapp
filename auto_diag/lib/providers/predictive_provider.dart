import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/predictive_service.dart';
import '../models/sensor_reading.dart';
import 'obd_provider.dart';

class PredictiveProvider extends ChangeNotifier {
  final PredictiveService _service = PredictiveService();

  List<PredictiveFailure> _predictions = [];
  bool _active = false;
  Timer? _analysisTimer;
  bool _initialized = false;

  PredictiveService get service => _service;
  List<PredictiveFailure> get predictions => _predictions;
  bool get active => _active;
  int get predictiveScore => _service.predictiveScore;
  int get daysToNextFailure => _service.daysToNextPredictedFailure;

  bool get initialized => _initialized;

  void init(ObdProvider obd) {
    if (_initialized) return;
    _initialized = true;
    obd.addListener(() {
      if (obd.sensorData.isNotEmpty) {
        recordReadings(obd.sensorData);
      }
    });
  }

  List<PredictiveFailure> get criticalPredictions =>
    _predictions.where((p) => p.severity == 'r').toList();

  List<PredictiveFailure> get warningPredictions =>
    _predictions.where((p) => p.severity == 'o').toList();

  List<PredictiveFailure> get infoPredictions =>
    _predictions.where((p) => p.severity == 'b').toList();

  bool get hasCriticalPredictions => criticalPredictions.isNotEmpty;
  bool get hasWarningPredictions => warningPredictions.isNotEmpty;
  int get totalCount => _predictions.length;

  void recordReadings(Map<String, SensorReading> readings) {
    if (readings.isEmpty) return;
    for (final entry in readings.entries) {
      final r = entry.value;
      double warningThreshold, criticalThreshold;
      bool higherIsWorse;

      switch (entry.key) {
        case 'rpm':
          warningThreshold = 0.85; criticalThreshold = 0.95;
          higherIsWorse = true;
        case 'temp':
          warningThreshold = 0.78; criticalThreshold = 0.88;
          higherIsWorse = true;
        case 'battery':
          warningThreshold = 0.2; criticalThreshold = 0.15;
          higherIsWorse = false;
        case 'fuel':
          warningThreshold = 0.15; criticalThreshold = 0.10;
          higherIsWorse = false;
        case 'load':
          warningThreshold = 0.8; criticalThreshold = 0.9;
          higherIsWorse = true;
        default:
          warningThreshold = 0.8; criticalThreshold = 0.95;
          higherIsWorse = true;
      }

      _service.recordReading(
        entry.key, r.label, r.value, r.min, r.max, r.unit,
        warningThreshold: warningThreshold,
        criticalThreshold: criticalThreshold,
        higherIsWorse: higherIsWorse,
      );
    }

    _predictions = _service.analyze();
    notifyListeners();
  }

  void startAutoAnalysis() {
    _active = true;
    _analysisTimer?.cancel();
    _analysisTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _predictions = _service.analyze();
      notifyListeners();
    });
    notifyListeners();
  }

  void stopAutoAnalysis() {
    _active = false;
    _analysisTimer?.cancel();
    _analysisTimer = null;
    notifyListeners();
  }

  void refresh() {
    _predictions = _service.analyze();
    notifyListeners();
  }

  @override
  void dispose() {
    _analysisTimer?.cancel();
    super.dispose();
  }
}
