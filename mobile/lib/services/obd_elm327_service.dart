import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../models/obd_connection_state.dart';
import '../models/sensor_reading.dart';
import '../models/dtc_code.dart';
import 'obd_service.dart';

class ObdElm327Service extends ObdService {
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

  BluetoothConnection? _connection;
  Timer? _liveTimer;
  bool _connected = false;
  StringBuffer _readBuffer = StringBuffer();

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(String deviceAddress) async {
    _connectionController.add(ObdConnectionState.scanning);

    try {
      final device = BluetoothDevice(address: deviceAddress);
      _connectionController.add(ObdConnectionState.connecting);
      _connection = await BluetoothConnection.toAddress(device.address);

      _connection!.input!.listen(
        _onDataReceived,
        onDone: _onDisconnected,
      );

      await _initializeElm327();
      await _detectProtocol();
      await _readDtcCodes();

      _connected = true;
      _connectionController.add(ObdConnectionState.connected);
    } catch (e) {
      _connectionController.add(ObdConnectionState.error);
      rethrow;
    }
  }

  Future<void> _initializeElm327() async {
    await _sendCommand('ATZ');
    await Future.delayed(const Duration(milliseconds: 500));
    await _sendCommand('ATE0');
    await _sendCommand('ATL0');
    await _sendCommand('ATS0');
    await _sendCommand('ATH0');
    await _sendCommand('ATSP0');
  }

  Future<void> _detectProtocol() async {
    final response = await _sendCommand('ATDPN');
    final num = int.tryParse(response.trim());
    if (num != null) {
      final protocols = {
        1: ObdProtocol.j1850Pwm,
        2: ObdProtocol.j1850Vpw,
        3: ObdProtocol.iso9141,
        4: ObdProtocol.kwp2000,
        5: ObdProtocol.kwp2000,
        6: ObdProtocol.canBus,
        7: ObdProtocol.canBus,
        8: ObdProtocol.canBus,
        9: ObdProtocol.canBus,
      };
      _protocolController.add(protocols[num] ?? ObdProtocol.canBus);
    } else {
      _protocolController.add(ObdProtocol.canBus);
    }
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    await stopLiveData();
    try {
      await _sendCommand('ATZ');
    } catch (_) {}
    await _connection?.close();
    _connection = null;
    _connectionController.add(ObdConnectionState.disconnected);
  }

  @override
  Future<void> clearDtcCodes() async {
    await _sendCommand('AT04');
    await Future.delayed(const Duration(milliseconds: 300));
    _dtcController.add([]);
  }

  @override
  Future<void> startLiveData() async {
    _liveTimer?.cancel();
    await _readPids();
    _liveTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) async {
      await _readPids();
    });
  }

  @override
  Future<void> stopLiveData() async {
    _liveTimer?.cancel();
    _liveTimer = null;
  }

  Future<void> _readPids() async {
    try {
      final readings = <String, SensorReading>{};

      final rpmResponse = await _sendCommand('010C');
      final rpm = _parseRpm(rpmResponse);
      if (rpm != null) {
        readings['rpm'] = SensorReading(
          pid: '0x0C', label: 'RPM', value: rpm,
          min: 0, max: 7000, unit: 'tr/min',
          severity: rpm > 6500 ? 'r' : 'g',
        );
      }

      final tempResponse = await _sendCommand('0105');
      final temp = _parseTemperature(tempResponse);
      if (temp != null) {
        readings['temp'] = SensorReading(
          pid: '0x05', label: 'Temp. moteur', value: temp,
          min: 0, max: 120, unit: '°C',
          severity: temp > 100 ? 'r' : temp > 92 ? 'o' : 'g',
        );
      }

      final speedResponse = await _sendCommand('010D');
      final speed = _parseSpeed(speedResponse);
      if (speed != null) {
        readings['speed'] = SensorReading(
          pid: '0x0D', label: 'Vitesse', value: speed.toDouble(),
          min: 0, max: 200, unit: 'km/h', severity: 'g',
        );
      }

      final fuelResponse = await _sendCommand('012F');
      final fuel = _parseFuel(fuelResponse);
      if (fuel != null) {
        readings['fuel'] = SensorReading(
          pid: '0x2F', label: 'Carburant', value: fuel.toDouble(),
          min: 0, max: 100, unit: '%',
          severity: fuel < 15 ? 'r' : 'o',
        );
      }

      try {
        final voltageResponse = await _sendCommand('ATRV');
        final voltage = double.tryParse(voltageResponse.trim());
        if (voltage != null) {
          readings['battery'] = SensorReading(
            pid: '0x42', label: 'Batterie', value: voltage,
            min: 10, max: 15, unit: 'V', severity: 'g',
          );
        }
      } catch (_) {}

      final loadResponse = await _sendCommand('0104');
      final load = _parseLoad(loadResponse);
      if (load != null) {
        readings['load'] = SensorReading(
          pid: '0x04', label: 'Charge moteur', value: load.toDouble(),
          min: 0, max: 100, unit: '%', severity: 'g',
        );
      }

      _sensorController.add(readings);
    } catch (_) {}
  }

  Future<void> _readDtcCodes() async {
    try {
      final response = await _sendCommand('03');
      final codes = _parseDtcCodes(response);
      _dtcController.add(codes);
    } catch (_) {
      _dtcController.add([]);
    }
  }

  Future<String> _sendCommand(String cmd) async {
    if (_connection == null) throw Exception('Not connected');
    _readBuffer = StringBuffer();
    _connection!.output.add(utf8.encode('$cmd\r'));
    await _connection!.output.allSent;
    await Future.delayed(const Duration(milliseconds: 100));
    return _readBuffer.toString();
  }

  void _onDataReceived(Uint8List data) {
    _readBuffer.write(ascii.decode(data));
  }

  void _onDisconnected() {
    _connected = false;
    _connectionController.add(ObdConnectionState.disconnected);
  }

  double? _parseRpm(String response) {
    try {
      final hex = _extractHexBytes(response);
      if (hex.length >= 4) {
        final a = int.parse(hex.substring(0, 2), radix: 16);
        final b = int.parse(hex.substring(2, 4), radix: 16);
        return ((a * 256) + b) / 4.0;
      }
    } catch (_) {}
    return null;
  }

  double? _parseTemperature(String response) {
    try {
      final hex = _extractHexBytes(response);
      if (hex.length >= 2) {
        return (int.parse(hex.substring(0, 2), radix: 16) - 40).toDouble();
      }
    } catch (_) {}
    return null;
  }

  int? _parseSpeed(String response) {
    try {
      final hex = _extractHexBytes(response);
      if (hex.length >= 2) {
        return int.parse(hex.substring(0, 2), radix: 16);
      }
    } catch (_) {}
    return null;
  }

  int? _parseFuel(String response) {
    try {
      final hex = _extractHexBytes(response);
      if (hex.length >= 2) {
        return (int.parse(hex.substring(0, 2), radix: 16) * 100) ~/ 255;
      }
    } catch (_) {}
    return null;
  }

  int? _parseLoad(String response) {
    try {
      final hex = _extractHexBytes(response);
      if (hex.length >= 2) {
        return (int.parse(hex.substring(0, 2), radix: 16) * 100) ~/ 255;
      }
    } catch (_) {}
    return null;
  }

  String _extractHexBytes(String response) {
    return response.replaceAll(RegExp(r'[\s\r\n>]'), '').replaceAll('SEARCHING...', '');
  }

  List<DtcCode> _parseDtcCodes(String response) {
    final codes = <DtcCode>[];
    final hex = _extractHexBytes(response);
    if (hex.length < 4) return codes;

    final now = DateTime.now();
    final segments = RegExp(r'[0-9A-F]{6,}').allMatches(response);
    for (final seg in segments) {
      final codeStr = seg.group(0)!;
      if (codeStr.length < 4) continue;
      try {
        final code = _hexToDtc(codeStr);
        if (code != null) {
          codes.add(DtcCode(
            code: code,
            severity: code.startsWith('P0') ? (int.parse(code[3]) > 3 ? 'r' : 'o') : 'o',
            title: _describeDtc(code),
            description: _describeDtc(code),
            probableCause: _causeDtc(code),
            detectedAt: now,
          ));
        }
      } catch (_) {}
    }
    return codes;
  }

  String? _hexToDtc(String hex) {
    if (hex.length < 4) return null;
    final first = int.parse(hex.substring(0, 2), radix: 16);
    final prefix = switch ((first >> 6) & 0x03) {
      0 => 'P', 1 => 'C', 2 => 'B', 3 => 'U',
      _ => 'P',
    };
    final firstDigit = (first >> 4) & 0x03;
    final secondByte = int.parse(hex.substring(2, 4), radix: 16);
    final codeStr = secondByte.toRadixString(16).padLeft(2, '0').toUpperCase();
    return '$prefix$firstDigit${hex[1]}$codeStr';
  }

  String _describeDtc(String code) {
    return _dtcDatabase[code]?.title ?? 'Code défaut $code';
  }

  String _causeDtc(String code) {
    return _dtcDatabase[code]?.cause ?? 'Vérifier le système concerné';
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _connection?.close();
    _connectionController.close();
    _sensorController.close();
    _dtcController.close();
    _protocolController.close();
  }
}

class _DtcInfo {
  final String title;
  final String cause;
  const _DtcInfo(this.title, this.cause);
}

const _dtcDatabase = {
  'P0420': _DtcInfo('Catalyseur — efficacité insuffisante', 'Catalyseur usé ou empoisonné'),
  'P0135': _DtcInfo('Capteur O2 amont — chauffe lente', 'Sonde λ défectueuse ou câblage'),
  'P0171': _DtcInfo('Mélange trop pauvre — banc 1', 'Fuite admission ou injecteurs encrassés'),
  'P0300': _DtcInfo('Ratés d\'allumage aléatoires', 'Bougies, bobines ou injecteurs défectueux'),
  'P0301': _DtcInfo('Raté d\'allumage cylindre 1', 'Bougie ou bobine cylindre 1'),
  'P0302': _DtcInfo('Raté d\'allumage cylindre 2', 'Bougie ou bobine cylindre 2'),
  'P0303': _DtcInfo('Raté d\'allumage cylindre 3', 'Bougie ou bobine cylindre 3'),
  'P0304': _DtcInfo('Raté d\'allumage cylindre 4', 'Bougie ou bobine cylindre 4'),
  'P0401': _DtcInfo('EGR — débit insuffisant', 'Van EGR encrassée ou défectueuse'),
  'P0402': _DtcInfo('EGR — débit excessif', 'Van EGR bloquée ouverte'),
  'P0500': _DtcInfo('Capteur de vitesse véhicule', 'Capteur VSS défectueux'),
  'P0505': _DtcInfo('Système de ralenti', 'Moteur pas à pas IAC ou fuite d\'air'),
  'P0606': _DtcInfo('ECU — défaillance processeur', 'Calculateur moteur défectueux'),
  'P0700': _DtcInfo('Transmission — défaut général', 'Vérifier la boîte de vitesses'),
  'P1135': _DtcInfo('Capteur O2 chauffant', 'Résistance de chauffe capteur O2'),
  'P1295': _DtcInfo('Tension batterie trop basse', 'Batterie ou alternateur défaillant'),
};
