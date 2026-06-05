import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/obd_connection_state.dart';
import '../models/sensor_reading.dart';
import '../services/obd_service.dart';
import '../services/switchable_obd_service.dart';
import '../services/coolant_alert_service.dart';
import '../services/session_recording_service.dart';
import '../services/vehicle_profile_service.dart';
import '../services/fcm_service.dart';

class ObdProvider extends ChangeNotifier {
  final ObdService _service;
  CoolantAlertService? _coolant;
  SessionRecordingService? _sessions;
  VehicleProfileService? _profiles;
  String? _lastDeviceAddress;

  ObdConnectionState _connectionState = ObdConnectionState.disconnected;
  Map<String, SensorReading> _sensorData = {};
  ObdProtocol _protocol = ObdProtocol.unknown;
  String? _errorMessage;
  bool _liveDataActive = false;

  StreamSubscription? _connSub;
  StreamSubscription? _sensorSub;
  StreamSubscription? _protocolSub;

  void bindServices({
    CoolantAlertService? coolant,
    SessionRecordingService? sessions,
    VehicleProfileService? profiles,
  }) {
    _coolant = coolant;
    _sessions = sessions;
    _profiles = profiles;
  }

  ObdProvider(this._service) {
    _connSub = _service.connectionState.listen((state) {
      _connectionState = state;
      if (state == ObdConnectionState.error && _errorMessage == null) {
        _errorMessage =
            'Erreur de connexion OBD-II — boîtier incompatible ou hors portée.\n'
            'Utilisez le mode démo ci-dessous.';
      }
      if (state == ObdConnectionState.disconnected &&
          _lastDeviceAddress != null &&
          _liveDataActive) {
        _scheduleReconnect();
      }
      notifyListeners();
    });
    _sensorSub = _service.sensorData.listen((data) {
      _sensorData = data;
      _coolant?.evaluate(data['temp']?.value);
      if (_sessions?.isRecording == true) {
        _sessions!.addSample(data.map((k, v) => MapEntry(k, v.value)));
      }
      notifyListeners();
    });
    _protocolSub = _service.protocol.listen((p) {
      _protocol = p;
      notifyListeners();
    });
  }

  ObdConnectionState get connectionState => _connectionState;
  Map<String, SensorReading> get sensorData => _sensorData;
  ObdProtocol get protocol => _protocol;
  String? get errorMessage => _errorMessage;
  bool get isConnected => _connectionState == ObdConnectionState.connected;
  bool get isConnecting =>
    _connectionState == ObdConnectionState.scanning ||
    _connectionState == ObdConnectionState.connecting;
  bool get liveDataActive => _liveDataActive;
  bool get hasSensorData => _sensorData.isNotEmpty;

  void _scheduleReconnect() {
    final addr = _lastDeviceAddress;
    if (addr == null) return;
    Future.delayed(const Duration(seconds: 3), () async {
      if (!_service.isConnected && _lastDeviceAddress == addr) {
        try {
          await _service.connect(addr);
        } catch (_) {}
      }
    });
  }

  Future<void> connect(String deviceAddress) async {
    _errorMessage = null;
    _lastDeviceAddress = deviceAddress;
    final service = _service;
    if (service is SwitchableObdService) {
      await service.useElm327();
    }
    notifyListeners();
    try {
      await _service.connect(deviceAddress);
    } catch (e) {
      _errorMessage =
          'Erreur de connexion OBD-II — boîtier incompatible ou hors portée.\n'
          'Utilisez le mode démo ci-dessous.';
      _connectionState = ObdConnectionState.error;
      notifyListeners();
    }
  }

  /// Connects using mock OBD data — no Bluetooth hardware required.
  Future<void> connectSimulator() async {
    _errorMessage = null;
    _lastDeviceAddress = kSimulatorDeviceAddress;
    final service = _service;
    if (service is SwitchableObdService) {
      await service.useSimulator();
    }
    notifyListeners();
    try {
      await _service.connect(kSimulatorDeviceAddress);
      await startLiveData();
    } catch (e) {
      _errorMessage = e.toString();
      _connectionState = ObdConnectionState.error;
      notifyListeners();
    }
  }

  bool get isSimulatorMode {
    if (_lastDeviceAddress == kSimulatorDeviceAddress) return true;
    final service = _service;
    return service is SwitchableObdService && service.isSimulator;
  }

  Future<void> disconnect() async {
    await _service.disconnect();
    _liveDataActive = false;
    _sensorData = {};
    notifyListeners();
  }

  Future<void> startLiveData() async {
    await _service.startLiveData();
    _liveDataActive = true;
    notifyListeners();
  }

  Future<void> startSessionRecording(String vehicleId) async {
    await _sessions?.start(vehicleId);
    if (!_liveDataActive) await startLiveData();
    notifyListeners();
  }

  Future<void> stopSessionRecording() async {
    final session = await _sessions?.stop();
    if (session != null) {
      await _profiles?.ingestSession(session);
    }
    notifyListeners();
  }

  bool get isRecordingSession => _sessions?.isRecording ?? false;

  void notifyNewDtc(int count) {
    if (count > 0) {
      FcmService.instance.showLocalNotification(
        title: 'Nouveau code DTC',
        body: '$count code(s) de panne détecté(s)',
      );
    }
  }

  Future<void> stopLiveData() async {
    await _service.stopLiveData();
    _liveDataActive = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _sensorSub?.cancel();
    _protocolSub?.cancel();
    _service.dispose();
    super.dispose();
  }
}
