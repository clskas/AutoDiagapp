import 'package:hive_flutter/hive_flutter.dart';

class DrivingSession {
  final String id;
  final String vehicleId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<Map<String, dynamic>> samples;

  DrivingSession({
    required this.id,
    required this.vehicleId,
    required this.startedAt,
    this.endedAt,
    this.samples = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicle_id': vehicleId,
        'started_at': startedAt.toIso8601String(),
        'ended_at': endedAt?.toIso8601String(),
        'samples': samples,
      };

  factory DrivingSession.fromJson(Map<String, dynamic> j) => DrivingSession(
        id: j['id'] as String,
        vehicleId: j['vehicle_id'] as String,
        startedAt: DateTime.parse(j['started_at'] as String),
        endedAt: j['ended_at'] != null ? DateTime.parse(j['ended_at'] as String) : null,
        samples: (j['samples'] as List?)?.cast<Map<String, dynamic>>() ?? [],
      );
}

class SessionRecordingService {
  static const _boxName = 'driving_sessions';
  Box? _box;
  DrivingSession? _active;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  bool get isRecording => _active != null;

  Future<void> start(String vehicleId) async {
    _active = DrivingSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      vehicleId: vehicleId,
      startedAt: DateTime.now(),
    );
  }

  void addSample(Map<String, dynamic> sensors) {
    if (_active == null) return;
    _active!.samples.add({
      't': DateTime.now().toIso8601String(),
      ...sensors,
    });
  }

  Future<DrivingSession?> stop() async {
    if (_active == null) return null;
    final ended = DrivingSession(
      id: _active!.id,
      vehicleId: _active!.vehicleId,
      startedAt: _active!.startedAt,
      endedAt: DateTime.now(),
      samples: List.from(_active!.samples),
    );
    await _box?.put(ended.id, ended.toJson());
    _active = null;
    return ended;
  }

  List<DrivingSession> listSessions({String? vehicleId}) {
    if (_box == null) return [];
    return _box!.values
        .map((e) => DrivingSession.fromJson(Map<String, dynamic>.from(e)))
        .where((s) => vehicleId == null || s.vehicleId == vehicleId)
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }
}
