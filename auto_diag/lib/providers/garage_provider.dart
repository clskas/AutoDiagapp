import 'package:flutter/foundation.dart';
import '../services/garage_service.dart';

class GarageProvider extends ChangeNotifier {
  final GarageService _service = GarageService();
  String _searchQuery = '';
  List<Garage> _results = [];

  GarageService get service => _service;
  List<Garage> get results => _results;
  List<Garage> get all => _service.all;
  String get searchQuery => _searchQuery;
  bool get hasResults => _results.isNotEmpty;
  int get totalCount => _service.all.length;

  List<Garage> get certified => _service.certifiedGarages;
  List<String> get availableCities => _service.availableCities;

  void search(String query) {
    _searchQuery = query;
    _results = _service.search(query);
    notifyListeners();
  }
}
