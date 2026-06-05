import 'vehicle_profile_service.dart';

/// Placeholder TFLite scorer — rule-based until `predictive_lite.tflite` is trained.
/// Wire `tflite_flutter` here when the model asset is available.
class TfliteScorer {
  bool _modelLoaded = false;

  Future<void> loadModel() async {
    // assets/models/predictive_lite.tflite — not bundled in dev
    _modelLoaded = false;
  }

  /// Returns anomaly score 0..1 (higher = more anomalous).
  double score(Map<String, double> current, VehicleProfile profile) {
    if (_modelLoaded) {
      // TFLite inference placeholder
      return 0;
    }
    if (!profile.isLearned) return 0;
    var hits = 0;
    var total = 0;
    for (final entry in current.entries) {
      final base = profile.baselineFor(entry.key);
      if (base == null || base.stdDev == 0) continue;
      total++;
      final z = (entry.value - base.mean).abs() / base.stdDev;
      if (z > 2.5) hits++;
    }
    if (total == 0) return 0;
    return (hits / total).clamp(0.0, 1.0);
  }
}
