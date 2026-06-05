import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/vehicle.dart';
import '../models/dtc_code.dart';
import '../models/user.dart';

typedef DtcHistoryEntry = Map<String, dynamic>;

class StorageService {
  static const _vehiclesBox = 'vehicles';
  static const _dtcBox = 'dtc_codes';
  static const _settingsBox = 'settings';
  static const _historyBox = 'dtc_history';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_vehiclesBox);
    await Hive.openBox(_dtcBox);
    await Hive.openBox(_settingsBox);
    await Hive.openBox(_historyBox);
  }

  Box get _vehicles => Hive.box(_vehiclesBox);
  Box get _dtc => Hive.box(_dtcBox);
  Box get _settings => Hive.box(_settingsBox);
  Box get _history => Hive.box(_historyBox);

  Vehicle? get activeVehicle {
    final data = _settings.get('active_vehicle');
    if (data == null) return null;
    return Vehicle.fromJson(Map<String, dynamic>.from(data));
  }

  set activeVehicle(Vehicle? v) {
    if (v == null) {
      _settings.delete('active_vehicle');
    } else {
      _settings.put('active_vehicle', v.toJson());
    }
  }

  Future<void> saveVehicle(Vehicle v) async {
    await _vehicles.put(v.id, v.toJson());
    activeVehicle = v;
  }

  List<Vehicle> getVehicles() {
    return _vehicles.values.map((e) => Vehicle.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> saveDtcCodes(List<DtcCode> codes) async {
    final key = activeVehicle?.id ?? 'default';
    await _dtc.put(key, codes.map((c) => c.toJson()).toList());
  }

  List<DtcCode> getDtcCodes() {
    final key = activeVehicle?.id ?? 'default';
    final data = _dtc.get(key);
    if (data == null) return [];
    return (data as List).map((e) => DtcCode.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> clearDtcCodes() async {
    final key = activeVehicle?.id ?? 'default';
    await _dtc.delete(key);
  }

  Future<void> addDtcHistory(List<DtcCode> codes, int mileage) async {
    final key = '${activeVehicle?.id ?? 'default'}_${DateTime.now().millisecondsSinceEpoch}';
    await _history.put(key, {
      'vehicle_id': activeVehicle?.id ?? 'default',
      'timestamp': DateTime.now().toIso8601String(),
      'mileage': mileage,
      'codes': codes.map((c) => c.toJson()).toList(),
    });
  }

  List<DtcHistoryEntry> getDtcHistory({String? vehicleId}) {
    final all = _history.values.cast<DtcHistoryEntry>().toList();
    if (vehicleId != null) {
      all.removeWhere((e) => e['vehicle_id'] != vehicleId);
    }
    all.sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
    return all;
  }

  Future<void> clearDtcHistory() async {
    await _history.clear();
  }

  String? getString(String key) => _settings.get(key) as String?;
  Future<void> setString(String key, String value) async => _settings.put(key, value);
  bool? getBool(String key) => _settings.get(key) as bool?;
  Future<void> setBool(String key, bool value) async => _settings.put(key, value);
  List<String>? getStringList(String key) {
    final data = _settings.get(key);
    if (data == null) return null;
    return (data as List).cast<String>();
  }

  Future<void> setStringList(String key, List<String> value) async =>
      _settings.put(key, value);

  String? getAuthToken() => getString('auth_token');

  Future<void> saveAuthToken(String token) async => setString('auth_token', token);

  AppUser? getSavedUser() {
    final raw = getString('user_json');
    if (raw == null) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(AppUser user) async =>
      setString('user_json', jsonEncode(user.toJson()));

  Future<void> clearAuth() async {
    await _settings.delete('auth_token');
    await _settings.delete('user_json');
  }
}
