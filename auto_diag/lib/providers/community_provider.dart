import 'package:flutter/foundation.dart';
import '../services/community_service.dart';
import 'vehicle_provider.dart';

class CommunityProvider extends ChangeNotifier {
  final CommunityService _service = CommunityService();
  String _searchQuery = '';
  List<KnownIssue> _results = [];
  List<KnownIssue> _vehicleIssues = [];
  String? _selectedMake;
  bool _initialized = false;

  CommunityService get service => _service;
  List<KnownIssue> get results => _results;
  List<KnownIssue> get vehicleIssues => _vehicleIssues;
  String get searchQuery => _searchQuery;
  String? get selectedMake => _selectedMake;
  bool get hasResults => _results.isNotEmpty;
  bool get hasVehicleIssues => _vehicleIssues.isNotEmpty;

  bool get initialized => _initialized;

  void init(VehicleProvider vp) {
    if (_initialized) return;
    _initialized = true;
    vp.addListener(() {
      final v = vp.activeVehicle;
      if (v != null) {
        _vehicleIssues = _service.getForVehicle(v.make, v.model, v.year);
        notifyListeners();
      }
    });
    final v = vp.activeVehicle;
    if (v != null) {
      _vehicleIssues = _service.getForVehicle(v.make, v.model, v.year);
    }
  }

  List<String> get availableMakes => _service.availableMakes;

  void search(String query) {
    _searchQuery = query;
    if (query.length < 2) {
      _results = [];
    } else {
      _results = _service.search(query);
    }
    notifyListeners();
  }

  void loadForVehicle(String make, String model, int year) {
    _vehicleIssues = _service.getForVehicle(make, model, year);
    notifyListeners();
  }

  void selectMake(String? make) {
    _selectedMake = make;
    notifyListeners();
  }

  List<KnownIssue> getByMake(String make) => _service.getByMake(make);

  List<String> getModelsForMake(String make) => _service.getModelsForMake(make);
}
