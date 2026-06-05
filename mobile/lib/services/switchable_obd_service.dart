import 'dart:async';
import '../models/dtc_code.dart';
import '../models/obd_connection_state.dart';
import '../models/sensor_reading.dart';
import 'obd_elm327_service.dart';
import 'obd_service.dart';

/// Routes OBD traffic through either real ELM327 or mock simulator.
/// Both [ObdProvider] and [DtcProvider] share one instance so switching
/// the delegate keeps streams in sync.
class SwitchableObdService extends ObdService {
  final _connectionController = StreamController<ObdConnectionState>.broadcast();
  final _sensorController = StreamController<Map<String, SensorReading>>.broadcast();
  final _dtcController = StreamController<List<DtcCode>>.broadcast();
  final _protocolController = StreamController<ObdProtocol>.broadcast();

  ObdService _delegate;
  final List<StreamSubscription<dynamic>> _subs = [];

  bool get isSimulator => _delegate is MockObdService;

  SwitchableObdService(ObdService initial) : _delegate = initial {
    _wireDelegate();
  }

  void _wireDelegate() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _subs.add(_delegate.connectionState.listen(_connectionController.add));
    _subs.add(_delegate.sensorData.listen(_sensorController.add));
    _subs.add(_delegate.dtcCodes.listen(_dtcController.add));
    _subs.add(_delegate.protocol.listen(_protocolController.add));
  }

  Future<void> useSimulator() async {
    if (_delegate is MockObdService) return;
    if (_delegate.isConnected) await _delegate.disconnect();
    _delegate.dispose();
    _delegate = MockObdService();
    _wireDelegate();
  }

  Future<void> useElm327() async {
    if (_delegate is ObdElm327Service) return;
    if (_delegate.isConnected) await _delegate.disconnect();
    _delegate.dispose();
    _delegate = ObdElm327Service();
    _wireDelegate();
  }

  @override
  Stream<ObdConnectionState> get connectionState => _connectionController.stream;

  @override
  Stream<Map<String, SensorReading>> get sensorData => _sensorController.stream;

  @override
  Stream<List<DtcCode>> get dtcCodes => _dtcController.stream;

  @override
  Stream<ObdProtocol> get protocol => _protocolController.stream;

  @override
  bool get isConnected => _delegate.isConnected;

  @override
  Future<void> connect(String deviceAddress) => _delegate.connect(deviceAddress);

  @override
  Future<void> disconnect() => _delegate.disconnect();

  @override
  Future<void> clearDtcCodes() => _delegate.clearDtcCodes();

  @override
  Future<void> startLiveData() => _delegate.startLiveData();

  @override
  Future<void> stopLiveData() => _delegate.stopLiveData();

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _delegate.dispose();
    _connectionController.close();
    _sensorController.close();
    _dtcController.close();
    _protocolController.close();
  }
}
