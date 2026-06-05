import 'dart:async';
import 'dart:math';
import '../models/obd_connection_state.dart';
import '../models/sensor_reading.dart';
import '../models/dtc_code.dart';

/// Address used when connecting via demo/simulator mode (no Bluetooth).
const kSimulatorDeviceAddress = 'SIMULATOR';
const kSimulatorDeviceName = 'Simulateur OBD-II (démo)';

abstract class ObdService {
  Stream<ObdConnectionState> get connectionState;
  Stream<Map<String, SensorReading>> get sensorData;
  Stream<List<DtcCode>> get dtcCodes;
  Stream<ObdProtocol> get protocol;

  Future<void> connect(String deviceAddress);
  Future<void> disconnect();
  Future<void> clearDtcCodes();
  Future<void> startLiveData();
  Future<void> stopLiveData();
  bool get isConnected;
  void dispose();
}

class MockObdService extends ObdService {
  final _connectionController = StreamController<ObdConnectionState>.broadcast();
  final _sensorController = StreamController<Map<String, SensorReading>>.broadcast();
  final _dtcController = StreamController<List<DtcCode>>.broadcast();
  final _protocolController = StreamController<ObdProtocol>.broadcast();

  @override
  Stream<ObdConnectionState> get connectionState => _connectionController.stream;
  @override
  Stream<Map<String, SensorReading>> get sensorData => _sensorController.stream;
  @override
  Stream<List<DtcCode>> get dtcCodes => _dtcController.stream;
  @override
  Stream<ObdProtocol> get protocol => _protocolController.stream;

  Timer? _liveTimer;
  bool _connected = false;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(String deviceAddress) async {
    _connectionController.add(ObdConnectionState.scanning);
    await Future.delayed(const Duration(milliseconds: 800));
    _connectionController.add(ObdConnectionState.connecting);
    await Future.delayed(const Duration(milliseconds: 1200));
    _connected = true;
    _connectionController.add(ObdConnectionState.connected);
    _protocolController.add(ObdProtocol.canBus);
    _dtcController.add(DtcCode.commonCodes(DateTime.now()));
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    await stopLiveData();
    _connectionController.add(ObdConnectionState.disconnected);
  }

  @override
  Future<void> clearDtcCodes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _dtcController.add([]);
  }

  @override
  Future<void> startLiveData() async {
    _liveTimer?.cancel();
    _liveTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      _sensorController.add(_generateMockReadings());
    });
    _sensorController.add(_generateMockReadings());
  }

  @override
  Future<void> stopLiveData() async {
    _liveTimer?.cancel();
    _liveTimer = null;
  }

  Map<String, SensorReading> _generateMockReadings() {
    final r = Random();
    return {
      'rpm': SensorReading(
        pid: '0x0C', label: 'RPM', value: 800 + r.nextDouble() * 5200,
        min: 0, max: 7000, unit: 'tr/min',
        severity: (800 + r.nextDouble() * 5200) > 6500 ? 'r' : 'g',
      ),
      'speed': SensorReading(
        pid: '0x0D', label: 'Vitesse', value: r.nextDouble() * 140,
        min: 0, max: 200, unit: 'km/h', severity: 'g',
      ),
      'temp': SensorReading(
        pid: '0x05', label: 'Temp. moteur', value: 75 + r.nextDouble() * 35,
        min: 0, max: 120, unit: '°C',
        severity: (75 + r.nextDouble() * 35) > 100 ? 'r' : (75 + r.nextDouble() * 35) > 92 ? 'o' : 'g',
      ),
      'battery': SensorReading(
        pid: '0x42', label: 'Batterie', value: 12.5 + r.nextDouble() * 2,
        min: 10, max: 15, unit: 'V', severity: 'g',
      ),
      'fuel': SensorReading(
        pid: '0x2F', label: 'Carburant', value: 5 + r.nextDouble() * 90,
        min: 0, max: 100, unit: '%',
        severity: (5 + r.nextDouble() * 90) < 15 ? 'r' : 'o',
      ),
      'load': SensorReading(
        pid: '0x04', label: 'Charge moteur', value: 10 + r.nextDouble() * 80,
        min: 0, max: 100, unit: '%', severity: 'g',
      ),
    };
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _connectionController.close();
    _sensorController.close();
    _dtcController.close();
    _protocolController.close();
  }
}
