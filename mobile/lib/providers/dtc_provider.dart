import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/dtc_code.dart';
import '../services/obd_service.dart';
import '../services/storage_service.dart';
import '../services/dtc_lookup_service.dart';
import '../services/fcm_service.dart';

class DtcProvider extends ChangeNotifier {
  final ObdService _obdService;
  final StorageService _storage;

  List<DtcCode> _codes = [];
  List<DtcHistoryEntry> _history = [];
  bool _loading = false;
  int _lastCodeCount = 0;
  StreamSubscription? _dtcSub;

  DtcProvider(this._obdService, this._storage) {
    _codes = _storage.getDtcCodes();
    _history = _storage.getDtcHistory(vehicleId: _storage.activeVehicle?.id);
    _dtcSub = _obdService.dtcCodes.listen((codes) {
      final brand = _storage.activeVehicle?.make;
      _codes = codes.map((c) => _enrich(c, brand)).toList();
      if (_codes.length > _lastCodeCount && _lastCodeCount >= 0) {
        FcmService.instance.showLocalNotification(
          title: 'Nouveau code DTC',
          body: '${_codes.length - _lastCodeCount} nouveau(x) code(s) détecté(s)',
        );
      }
      _storage.saveDtcCodes(_codes);
      if (_codes.length != _lastCodeCount || _codes.isEmpty && _lastCodeCount > 0) {
        _storage.addDtcHistory(codes, _storage.activeVehicle?.mileage ?? 0);
        _history = _storage.getDtcHistory(vehicleId: _storage.activeVehicle?.id);
        _lastCodeCount = codes.length;
      }
      notifyListeners();
    });
  }

  List<DtcCode> get codes => _codes;
  List<DtcCode> get activeCodes => _codes.where((c) => !c.isPending).toList();
  List<DtcCode> get pendingCodes => _codes.where((c) => c.isPending).toList();
  List<DtcHistoryEntry> get history => _history;
  bool get loading => _loading;
  int get activeCount => activeCodes.length;
  int get pendingCount => pendingCodes.length;
  int get totalCount => _codes.length;
  int get historyCount => _history.length;

  bool get hasCriticalCodes => _codes.any((c) => c.severity == 'r');
  bool get hasWarningCodes => _codes.any((c) => c.severity == 'o');

  Future<void> clearCodes() async {
    _loading = true;
    notifyListeners();
    await _obdService.clearDtcCodes();
    await _storage.clearDtcCodes();
    _codes = [];
    _loading = false;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _storage.clearDtcHistory();
    _history = [];
    notifyListeners();
  }

  void refreshHistory() {
    _history = _storage.getDtcHistory(vehicleId: _storage.activeVehicle?.id);
    notifyListeners();
  }

  DtcCode _enrich(DtcCode c, String? brand) {
    final hit = DtcLookupService.instance.lookup(c.code, brand: brand);
    if (hit == null) return c;
    return DtcCode(
      code: c.code,
      severity: hit.severity,
      title: hit.title,
      description: hit.description,
      probableCause: hit.causes.isNotEmpty ? hit.causes.first : c.probableCause,
      recommendation: hit.recommendation,
      isPending: c.isPending,
      detectedAt: c.detectedAt,
    );
  }

  double confidenceFor(String code, {String? brand}) {
    return DtcLookupService.instance.lookup(code, brand: brand)?.confidence ?? 0.65;
  }

  @override
  void dispose() {
    _dtcSub?.cancel();
    super.dispose();
  }
}
