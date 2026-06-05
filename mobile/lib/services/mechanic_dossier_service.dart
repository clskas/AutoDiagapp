import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/customer_vehicle.dart';
import 'api_service.dart';
import 'sync_service.dart';

class MechanicDossierService {
  static const _boxName = 'mechanic_dossiers';

  final ApiService _api;
  final SyncService _sync;
  Box? _box;

  MechanicDossierService(this._api, this._sync);

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  Future<List<CustomerVehicle>> listVehicles({String? query}) async {
    try {
      final q = query != null && query.isNotEmpty ? '?q=${Uri.encodeQueryComponent(query)}' : '';
      final r = await http.get(
        Uri.parse('${_api.baseUrl}/mechanic/vehicles$q'),
        headers: _api.headers,
      );
      if (r.statusCode == 200) {
        final list = (jsonDecode(r.body) as List)
            .map((e) => CustomerVehicle.fromJson(e as Map<String, dynamic>))
            .toList();
        await _cacheVehicles(list);
        return list;
      }
    } catch (e) {
      debugPrint('Mechanic vehicles offline: $e');
    }
    return _cachedVehicles(query: query);
  }

  Future<CustomerVehicle?> createVehicle({
    required String make,
    required String model,
    String customerName = '',
    int? customerId,
    String plate = '',
    int year = 2010,
    int mileage = 0,
  }) async {
    final payload = {
      'type': 'mechanic_dossier',
      'make': make,
      'model': model,
      'customer_name': customerName,
      'customer_id': customerId,
      'plate': plate,
      'year': year,
      'mileage': mileage,
    };
    try {
      final r = await http.post(
        Uri.parse('${_api.baseUrl}/mechanic/vehicles'),
        headers: _api.headers,
        body: jsonEncode({
          'make': make,
          'model': model,
          'customer_name': customerName,
          'customer_id': customerId,
          'plate': plate,
          'year': year,
          'mileage': mileage,
        }),
      );
      if (r.statusCode == 200) {
        return CustomerVehicle.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('Create vehicle offline: $e');
    }
    await _sync.enqueue('mechanic_dossier', payload);
    final local = CustomerVehicle(
      id: DateTime.now().millisecondsSinceEpoch,
      customerName: customerName,
      make: make,
      model: model,
      year: year,
      plate: plate,
      mileage: mileage,
    );
    await _box?.put('local_${local.id}', local.toJson());
    return local;
  }

  Future<List<DiagnosticRecord>> getDiagnostics(int vehicleId) async {
    try {
      final r = await http.get(
        Uri.parse('${_api.baseUrl}/mechanic/vehicles/$vehicleId/diagnostics'),
        headers: _api.headers,
      );
      if (r.statusCode == 200) {
        return (jsonDecode(r.body) as List)
            .map((e) => DiagnosticRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Diagnostics offline: $e');
    }
    return [];
  }

  Future<bool> saveDiagnostic({
    required int vehicleId,
    required List<String> dtcCodes,
    required Map<String, double> sensors,
    required int healthScore,
    String notes = '',
  }) async {
    final payload = {
      'type': 'diagnostic_save',
      'vehicle_id': vehicleId,
      'dtc_codes': dtcCodes,
      'sensors': sensors,
      'health_score': healthScore,
      'notes': notes,
    };
    try {
      final r = await http.post(
        Uri.parse('${_api.baseUrl}/mechanic/diagnostics'),
        headers: _api.headers,
        body: jsonEncode({
          'vehicle_id': vehicleId,
          'dtc_codes': dtcCodes,
          'sensors': sensors,
          'health_score': healthScore,
          'notes': notes,
        }),
      );
      if (r.statusCode == 200) return true;
    } catch (e) {
      debugPrint('Save diagnostic offline: $e');
    }
    await _sync.enqueue('diagnostic_save', payload);
    return false;
  }

  Future<void> _cacheVehicles(List<CustomerVehicle> list) async {
    for (final v in list) {
      await _box?.put('v_${v.id}', v.toJson());
    }
  }

  List<CustomerVehicle> _cachedVehicles({String? query}) {
    if (_box == null) return [];
    final all = _box!.values
        .map((e) => CustomerVehicle.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    if (query == null || query.isEmpty) return all;
    final needle = query.toLowerCase();
    return all.where((v) {
      final hay = '${v.customerName} ${v.plate} ${v.make} ${v.model}'.toLowerCase();
      return hay.contains(needle);
    }).toList();
  }
}
