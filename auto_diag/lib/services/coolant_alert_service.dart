import 'package:flutter/material.dart';
import 'vehicle_profile_service.dart';

enum CoolantAlertLevel { none, warning, critical }

class CoolantAlertState {
  final CoolantAlertLevel level;
  final double temperature;
  final bool acknowledged;
  final bool personalized;

  const CoolantAlertState({
    this.level = CoolantAlertLevel.none,
    this.temperature = 0,
    this.acknowledged = true,
    this.personalized = false,
  });

  bool get isActive =>
      !acknowledged &&
      (level == CoolantAlertLevel.warning || level == CoolantAlertLevel.critical);

  String get message {
    switch (level) {
      case CoolantAlertLevel.critical:
        return personalized
            ? 'Surchauffe critique (seuil appris) — arrêtez le véhicule.'
            : 'Surchauffe critique (>108°C) — arrêtez le véhicule et laissez refroidir.';
      case CoolantAlertLevel.warning:
        return personalized
            ? 'Température élevée (seuil appris) — réduisez la charge moteur.'
            : 'Température élevée (>100°C) — réduisez la charge moteur.';
      default:
        return '';
    }
  }

  CoolantAlertState copyWith({
    CoolantAlertLevel? level,
    double? temperature,
    bool? acknowledged,
    bool? personalized,
  }) =>
      CoolantAlertState(
        level: level ?? this.level,
        temperature: temperature ?? this.temperature,
        acknowledged: acknowledged ?? this.acknowledged,
        personalized: personalized ?? this.personalized,
      );
}

class CoolantAlertService extends ChangeNotifier {
  CoolantAlertState _state = const CoolantAlertState();
  VehicleProfileService? _profiles;
  String? _vehicleId;

  CoolantAlertState get state => _state;

  void bindProfileService(VehicleProfileService profiles, {String? vehicleId}) {
    _profiles = profiles;
    _vehicleId = vehicleId;
  }

  void setVehicleId(String? id) => _vehicleId = id;

  void evaluate(double? celsius) {
    if (celsius == null) return;
    var warning = 100.0;
    var critical = 108.0;
    var personalized = false;
    if (_profiles != null && _vehicleId != null) {
      final t = _profiles!.coolantThresholds(_vehicleId!);
      warning = t.warning;
      critical = t.critical;
      personalized = _profiles!.getProfile(_vehicleId!).isLearned;
    }
    CoolantAlertLevel level = CoolantAlertLevel.none;
    if (celsius > critical) {
      level = CoolantAlertLevel.critical;
    } else if (celsius > warning) {
      level = CoolantAlertLevel.warning;
    }
    if (level == CoolantAlertLevel.none) {
      _state = CoolantAlertState(temperature: celsius, acknowledged: true, personalized: personalized);
    } else if (level != _state.level || celsius != _state.temperature) {
      _state = CoolantAlertState(
        level: level,
        temperature: celsius,
        acknowledged: false,
        personalized: personalized,
      );
    } else {
      _state = _state.copyWith(temperature: celsius, personalized: personalized);
    }
    notifyListeners();
  }

  void acknowledge() {
    _state = _state.copyWith(acknowledged: true);
    notifyListeners();
  }
}
