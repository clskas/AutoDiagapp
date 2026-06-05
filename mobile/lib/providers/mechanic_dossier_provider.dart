import 'package:flutter/foundation.dart';
import '../models/customer_vehicle.dart';
import '../services/mechanic_dossier_service.dart';

class MechanicDossierProvider extends ChangeNotifier {
  final MechanicDossierService _service;

  List<CustomerVehicle> _vehicles = [];
  List<DiagnosticRecord> _diagnostics = [];
  String _query = '';
  bool _loading = false;
  int? _selectedVehicleId;

  MechanicDossierProvider(this._service);

  List<CustomerVehicle> get vehicles => _vehicles;
  List<DiagnosticRecord> get diagnostics => _diagnostics;
  String get query => _query;
  bool get loading => _loading;
  int? get selectedVehicleId => _selectedVehicleId;

  Future<void> load({String? query}) async {
    _loading = true;
    _query = query ?? _query;
    notifyListeners();
    _vehicles = await _service.listVehicles(query: _query.isEmpty ? null : _query);
    _loading = false;
    notifyListeners();
  }

  Future<void> search(String q) async {
    _query = q;
    await load(query: q);
  }

  Future<CustomerVehicle?> addVehicle({
    required String make,
    required String model,
    String customerName = '',
    String plate = '',
  }) async {
    final v = await _service.createVehicle(
      make: make,
      model: model,
      customerName: customerName,
      plate: plate,
    );
    if (v != null) await load();
    return v;
  }

  Future<void> selectVehicle(int id) async {
    _selectedVehicleId = id;
    _diagnostics = await _service.getDiagnostics(id);
    notifyListeners();
  }

  Future<bool> saveCurrentDiagnostic({
    required int vehicleId,
    required List<String> dtcCodes,
    required Map<String, double> sensors,
    required int healthScore,
  }) async {
    final ok = await _service.saveDiagnostic(
      vehicleId: vehicleId,
      dtcCodes: dtcCodes,
      sensors: sensors,
      healthScore: healthScore,
    );
    await selectVehicle(vehicleId);
    return ok;
  }
}
