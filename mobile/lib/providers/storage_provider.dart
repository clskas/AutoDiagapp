import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class StorageProvider extends ChangeNotifier {
  final StorageService _storage;
  final ApiService? _api;

  static const defaultGauges = ['rpm', 'speed', 'temp', 'battery', 'load'];

  StorageProvider(this._storage, [this._api]) {
    _imperialUnits = _storage.getBool('imperial_units') ?? false;
    _darkMode = _storage.getBool('dark_mode') ?? false;
    _locale = _storage.getString('locale') ?? 'auto';
    _cloudSyncOptIn = _storage.getBool('cloud_sync_opt_in') ?? false;
    _gaugeKeys = _storage.getStringList('gauge_keys') ?? List.from(defaultGauges);
    _apiBaseUrl = ApiConfig.normalize(
      _storage.getString(ApiConfig.storageKey) ?? ApiConfig.factoryDefault,
    );
    _api?.setBaseUrl(_apiBaseUrl);
  }

  bool _imperialUnits = false;
  bool _darkMode = false;
  String _locale = 'auto';
  bool _cloudSyncOptIn = false;
  List<String> _gaugeKeys = List.from(defaultGauges);
  String _apiBaseUrl = ApiConfig.factoryDefault;

  bool get imperialUnits => _imperialUnits;
  bool get darkMode => _darkMode;
  String get locale => _locale;
  bool get cloudSyncOptIn => _cloudSyncOptIn;
  List<String> get gaugeKeys => List.unmodifiable(_gaugeKeys);
  String get apiBaseUrl => _apiBaseUrl;
  String get apiDisplayHost => ApiConfig.displayHost(_apiBaseUrl);
  ApiService? get apiService => _api;

  Future<void> setImperialUnits(bool v) async {
    _imperialUnits = v;
    await _storage.setBool('imperial_units', v);
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    _darkMode = v;
    await _storage.setBool('dark_mode', v);
    notifyListeners();
  }

  Future<void> setLocale(String v) async {
    _locale = v;
    await _storage.setString('locale', v);
    notifyListeners();
  }

  Future<void> setCloudSyncOptIn(bool v) async {
    _cloudSyncOptIn = v;
    await _storage.setBool('cloud_sync_opt_in', v);
    notifyListeners();
  }

  Future<void> setGaugeKeys(List<String> keys) async {
    _gaugeKeys = keys.isEmpty ? List.from(defaultGauges) : keys;
    await _storage.setStringList('gauge_keys', _gaugeKeys);
    notifyListeners();
  }

  Future<void> toggleGauge(String key) async {
    final next = List<String>.from(_gaugeKeys);
    if (next.contains(key)) {
      if (next.length > 1) next.remove(key);
    } else {
      next.add(key);
    }
    await setGaugeKeys(next);
  }

  Future<void> setApiBaseUrl(String hostInput) async {
    final normalized = ApiConfig.normalize(hostInput);
    _apiBaseUrl = normalized;
    await _storage.setString(ApiConfig.storageKey, normalized);
    _api?.setBaseUrl(normalized);
    notifyListeners();
  }

  bool get apiUrlPromptShown => _storage.getBool(ApiConfig.firstLaunchPromptKey) ?? false;

  Future<void> markApiUrlPromptShown() async {
    await _storage.setBool(ApiConfig.firstLaunchPromptKey, true);
  }
}
