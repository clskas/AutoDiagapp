import 'package:flutter/foundation.dart';
import '../models/vehicle.dart';
import '../services/storage_service.dart';
import '../services/vehicle_profile_service.dart';

class VehicleProvider extends ChangeNotifier {
  final StorageService _storage;
  final VehicleProfileService _profiles;

  Vehicle? _activeVehicle;
  List<Vehicle> _vehicles = [];

  VehicleProvider(this._storage, this._profiles) {
    _activeVehicle = _storage.activeVehicle;
    _vehicles = _storage.getVehicles();
  }

  Vehicle? get activeVehicle => _activeVehicle;
  List<Vehicle> get vehicles => _vehicles;
  bool get hasActiveVehicle => _activeVehicle != null;

  int get healthScore {
    if (_activeVehicle == null) return 72;
    final profile = _profiles.getProfile(_activeVehicle!.id);
    if (profile.isLearned) {
      return _profiles.personalizedHealthScore(_activeVehicle!.id, {});
    }
    final index = _vehicles.indexOf(_activeVehicle!);
    return index >= 0 ? [72, 88, 91, 45, 61][index.clamp(0, 4)] : 72;
  }

  int healthScoreFromSensors(Map<String, double> sensors) {
    if (_activeVehicle == null) return healthScore;
    return _profiles.personalizedHealthScore(_activeVehicle!.id, sensors);
  }

  VehicleProfile get activeProfile =>
      _profiles.getProfile(_activeVehicle?.id ?? 'default');

  Future<void> setActiveVehicle(Vehicle v) async {
    _activeVehicle = v;
    _storage.activeVehicle = v;
    notifyListeners();
  }

  Future<void> addVehicle(Vehicle v) async {
    await _storage.saveVehicle(v);
    _vehicles = _storage.getVehicles();
    notifyListeners();
  }

  Future<void> removeVehicle(String id) async {
    _storage;
    _vehicles.removeWhere((v) => v.id == id);
    if (_activeVehicle?.id == id) {
      _activeVehicle = _vehicles.isNotEmpty ? _vehicles.first : null;
      _storage.activeVehicle = _activeVehicle;
    }
    notifyListeners();
  }

  Future<void> updateMileage(int km) async {
    if (_activeVehicle == null) return;
    final updated = Vehicle(
      id: _activeVehicle!.id,
      make: _activeVehicle!.make,
      model: _activeVehicle!.model,
      year: _activeVehicle!.year,
      licensePlate: _activeVehicle!.licensePlate,
      mileage: km,
      vin: _activeVehicle!.vin,
    );
    await setActiveVehicle(updated);
  }
}
