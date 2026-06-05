import 'package:flutter_test/flutter_test.dart';
import 'package:auto_diag/services/predictive_service.dart';

void main() {
  group('PredictiveService', () {
    late PredictiveService service;

    setUp(() {
      service = PredictiveService();
    });

    test('initial state is empty', () {
      expect(service.predictiveScore, 92);
      expect(service.daysToNextPredictedFailure, 365);
      expect(service.analyze(), isEmpty);
    });

    test('records readings and builds time series', () {
      service.recordReading('rpm', 'RPM', 2500, 0, 8000, 'tr/min');
      final series = service.getSeries('rpm');
      expect(series, isNotNull);
      expect(series!.values, [2500.0]);
      expect(series.label, 'RPM');
    });

    test('detects anomalous RPM spike', () {
      for (int i = 0; i < 15; i++) {
        service.recordReading('rpm', 'RPM', 2000 + (i % 3) * 100, 0, 8000, 'tr/min');
      }
      service.recordReading('rpm', 'RPM', 6500, 0, 8000, 'tr/min');
      final failures = service.analyze();
      final rpmSpike = failures.where((f) => f.id == 'rpm_spike').toList();
      expect(rpmSpike, isNotEmpty);
    });

    test('detects rising temperature trend', () {
      for (int i = 0; i < 25; i++) {
        service.recordReading('temp', 'Température', 40.0 + i * 4.0, 0, 140, '°C');
      }
      final failures = service.analyze();
      final tempTrend = failures.where((f) => f.id == 'temp_trend_up').toList();
      expect(tempTrend, isNotEmpty);
    });

    test('detects low battery voltage', () {
      for (int i = 0; i < 15; i++) {
        service.recordReading('battery', 'Batterie', 12.5 + (i % 3) * 0.1, 10, 15, 'V',
            warningThreshold: 0.2, criticalThreshold: 0.15, higherIsWorse: false);
      }
      service.recordReading('battery', 'Batterie', 11.8, 10, 15, 'V',
          warningThreshold: 0.2, criticalThreshold: 0.15, higherIsWorse: false);
      final failures = service.analyze();
      final batLow = failures.where((f) => f.id == 'battery_low').toList();
      expect(batLow, isNotEmpty);
    });

    test('detects falling battery trend (alternator)', () {
      for (int i = 0; i < 18; i++) {
        service.recordReading('battery', 'Batterie', 13.5 - i * 0.2, 10, 15, 'V',
            warningThreshold: 0.2, criticalThreshold: 0.15, higherIsWorse: false);
      }
      final failures = service.analyze();
      final altWarning = failures.where((f) => f.id == 'alternator_warning').toList();
      expect(altWarning, isNotEmpty);
    });

    test('predictive score decreases with anomalies', () {
      expect(service.predictiveScore, 92);
      for (int i = 0; i < 12; i++) {
        service.recordReading('rpm', 'RPM', 2000.0 + (i % 3) * 100.0, 0, 8000, 'tr/min');
      }
      service.recordReading('rpm', 'RPM', 6500, 0, 8000, 'tr/min');
      final failures = service.analyze();
      expect(failures, isNotEmpty);
      expect(service.predictiveScore, lessThan(80));
    });

    test('clear resets all state', () {
      service.recordReading('rpm', 'RPM', 2500, 0, 8000, 'tr/min');
      service.clear();
      expect(service.getSeries('rpm'), isNull);
      expect(service.predictiveScore, 92);
    });

    test('maintains max 100 data points', () {
      for (int i = 0; i < 150; i++) {
        service.recordReading('rpm', 'RPM', 2000.0 + i, 0, 8000, 'tr/min');
      }
      final series = service.getSeries('rpm');
      expect(series!.values.length, 100);
    });
  });
}
