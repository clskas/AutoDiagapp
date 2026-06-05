import 'package:flutter/foundation.dart';
import '../models/fleet_alert.dart';
import '../services/api_service.dart';
import '../services/fcm_service.dart';

class FleetAlertProvider extends ChangeNotifier {
  final ApiService _api;

  List<FleetAlert> _alerts = [];
  String? _severityFilter;
  bool _unreadOnly = false;
  bool _loading = false;

  FleetAlertProvider(this._api);

  List<FleetAlert> get alerts => _filtered;
  String? get severityFilter => _severityFilter;
  bool get unreadOnly => _unreadOnly;
  bool get loading => _loading;
  int get unreadCount => _alerts.where((a) => !a.read).length;

  List<FleetAlert> get _filtered {
    var list = _alerts;
    if (_unreadOnly) list = list.where((a) => !a.read).toList();
    if (_severityFilter != null) {
      list = list.where((a) => a.severity == _severityFilter).toList();
    }
    return list;
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _alerts = await _api.fetchAlerts(unreadOnly: _unreadOnly, severity: _severityFilter);
    _loading = false;
    notifyListeners();
  }

  void setSeverityFilter(String? s) {
    _severityFilter = s;
    notifyListeners();
    load();
  }

  void setUnreadOnly(bool v) {
    _unreadOnly = v;
    notifyListeners();
    load();
  }

  Future<void> markRead(int id) async {
    await _api.markAlertRead(id);
    await load();
  }

  void onPushReceived(String title, String body) {
    FcmService.instance.showLocalNotification(title: title, body: body);
    load();
  }
}
