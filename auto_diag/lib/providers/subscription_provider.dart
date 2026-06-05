import 'package:flutter/foundation.dart';
import '../models/subscription.dart';
import '../services/api_service.dart';

class SubscriptionProvider extends ChangeNotifier {
  final ApiService _api;
  List<SubscriptionPlan> plans = [];
  UserSubscription current = UserSubscription.free;
  bool loading = false;
  String? error;

  SubscriptionProvider(this._api);

  bool get hasProAccess => current.hasProAccess;

  Future<void> load() async {
    if (_api.headers['Authorization'] == null) {
      current = UserSubscription.free;
      notifyListeners();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final planJson = await _api.fetchSubscriptionPlans();
      plans = planJson.map(SubscriptionPlan.fromJson).toList();
      final subJson = await _api.fetchMySubscription();
      if (subJson != null) {
        current = UserSubscription.fromJson(subJson);
      }
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> subscribe(String planId) async {
    loading = true;
    notifyListeners();
    final result = await _api.verifySubscription(planId);
    loading = false;
    if (result != null) {
      await load();
      return true;
    }
    error = 'Échec de l\'activation';
    notifyListeners();
    return false;
  }
}
