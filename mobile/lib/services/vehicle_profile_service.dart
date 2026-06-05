import 'dart:math';
import 'package:collection/collection.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'session_recording_service.dart';
import 'tflite_scorer.dart';

class VehicleBaseline {
  final String pid;
  final double mean;
  final double stdDev;
  final int sampleCount;

  const VehicleBaseline({
    required this.pid,
    required this.mean,
    required this.stdDev,
    required this.sampleCount,
  });

  double get warningHigh => mean + max(2 * stdDev, pid == 'temp' ? 8 : 5);
  double get criticalHigh => mean + max(3 * stdDev, pid == 'temp' ? 12 : 8);
}

class VehicleProfile {
  final String vehicleId;
  final int sessionCount;
  final Map<String, VehicleBaseline> baselines;
  final DateTime updatedAt;

  const VehicleProfile({
    required this.vehicleId,
    required this.sessionCount,
    required this.baselines,
    required this.updatedAt,
  });

  bool get isLearned => sessionCount >= 2;

  VehicleBaseline? baselineFor(String pid) => baselines[pid];
}

class VehicleProfileService {
  static const _boxName = 'vehicle_profiles';
  final TfliteScorer _scorer = TfliteScorer();
  Box? _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  Future<void> ingestSession(DrivingSession session) async {
    if (session.samples.isEmpty) return;
    final key = session.vehicleId;
    final existing = _readRaw(key);
    final pidValues = <String, List<double>>{};
    for (final pid in ['temp', 'rpm', 'battery', 'fuel', 'load', 'speed']) {
      pidValues[pid] = List<double>.from(existing['pids']?[pid] ?? []);
    }
    for (final sample in session.samples) {
      sample.forEach((k, v) {
        if (k == 't') return;
        if (v is num) {
          pidValues.putIfAbsent(k, () => []);
          pidValues[k]!.add(v.toDouble());
        }
      });
    }
    for (final entry in pidValues.entries) {
      if (entry.value.length > 500) {
        pidValues[entry.key] = entry.value.sublist(entry.value.length - 500);
      }
    }
    final sessions = (existing['session_count'] as int? ?? 0) + 1;
    await _box?.put(key, {
      'vehicle_id': key,
      'session_count': sessions,
      'pids': pidValues,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  VehicleProfile getProfile(String vehicleId) {
    final raw = _readRaw(vehicleId);
    final pids = raw['pids'] as Map? ?? {};
    final baselines = <String, VehicleBaseline>{};
    pids.forEach((pid, values) {
      final list = (values as List).cast<num>().map((e) => e.toDouble()).toList();
      if (list.isEmpty) return;
      final m = list.sum / list.length;
      double sd = 0;
      if (list.length > 1) {
        sd = sqrt(list.map((v) => pow(v - m, 2)).sum / (list.length - 1));
      }
      baselines[pid.toString()] = VehicleBaseline(
        pid: pid.toString(),
        mean: m,
        stdDev: sd,
        sampleCount: list.length,
      );
    });
    return VehicleProfile(
      vehicleId: vehicleId,
      sessionCount: raw['session_count'] as int? ?? 0,
      baselines: baselines,
      updatedAt: DateTime.tryParse(raw['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  ({double warning, double critical}) coolantThresholds(String vehicleId) {
    final profile = getProfile(vehicleId);
    final temp = profile.baselineFor('temp');
    if (temp != null && temp.sampleCount >= 10) {
      return (warning: temp.warningHigh, critical: temp.criticalHigh);
    }
    return (warning: 100.0, critical: 108.0);
  }

  int personalizedHealthScore(String vehicleId, Map<String, double> current) {
    final profile = getProfile(vehicleId);
    if (!profile.isLearned) return 85;
    var score = 100.0;
    for (final entry in current.entries) {
      final base = profile.baselineFor(entry.key);
      if (base == null || base.stdDev == 0) continue;
      final z = (entry.value - base.mean).abs() / base.stdDev;
      if (z > 3) {
        score -= 15;
      } else if (z > 2) {
        score -= 8;
      } else if (z > 1.5) {
        score -= 3;
      }
    }
    final anomaly = _scorer.score(current, profile);
    score -= anomaly * 20;
    return score.round().clamp(15, 100);
  }

  Future<void> resetProfile(String vehicleId) async {
    await _box?.delete(vehicleId);
  }

  Map<String, dynamic> _readRaw(String vehicleId) {
    final data = _box?.get(vehicleId);
    if (data == null) return {'session_count': 0, 'pids': {}};
    return Map<String, dynamic>.from(data);
  }
}
