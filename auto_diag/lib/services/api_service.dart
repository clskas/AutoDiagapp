import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/fleet_alert.dart';

/// Result of a backend connectivity probe (GET /health).
class ApiConnectionTestResult {
  final bool ok;
  final String message;

  const ApiConnectionTestResult._(this.ok, this.message);

  factory ApiConnectionTestResult.success(String message) =>
      ApiConnectionTestResult._(true, message);

  factory ApiConnectionTestResult.failure(String message) =>
      ApiConnectionTestResult._(false, message);
}

class ApiService {

  ApiService({String? baseUrl})
      : baseUrl = baseUrl != null ? ApiConfig.normalize(baseUrl) : ApiConfig.factoryDefault;

  String baseUrl;

  void setBaseUrl(String url) {
    baseUrl = ApiConfig.normalize(url);
  }

  String? _token;



  void setToken(String? token) => _token = token;



  Map<String, String> get headers => {

        'Content-Type': 'application/json',

        if (_token != null) 'Authorization': 'Bearer $_token',

      };



  Map<String, String> get _headers => headers;

  /// GET /health on the server root (without /api/v1).
  Future<ApiConnectionTestResult> testConnection() async {
    final healthUrl = ApiConfig.healthUrl(baseUrl);
    try {
      final r = await http
          .get(Uri.parse(healthUrl))
          .timeout(const Duration(seconds: 5));
      if (r.statusCode != 200) {
        return ApiConnectionTestResult.failure(
          'Backend répond HTTP ${r.statusCode} — vérifiez ${ApiConfig.displayHost(baseUrl)}',
        );
      }
      try {
        final body = jsonDecode(r.body);
        if (body is Map && body['firebase_auth'] != true) {
          return ApiConnectionTestResult.failure(
            'Backend obsolète — redémarrez uvicorn avec la dernière version '
            '(connexion Google/Apple indisponible).',
          );
        }
      } catch (_) {}
      return ApiConnectionTestResult.success(
        'Connexion OK — ${ApiConfig.displayHost(baseUrl)}',
      );
    } catch (_) {
      return ApiConnectionTestResult.failure(
        'Impossible de joindre le backend — vérifiez qu\'il est démarré sur '
        '${ApiConfig.displayHost(baseUrl)}',
      );
    }
  }

  Future<Map<String, dynamic>?> dtcLookup(String code, {String? brand}) async {

    try {

      final q = brand != null ? '?brand=$brand' : '';

      final r = await http

          .get(Uri.parse('$baseUrl/dtc/lookup/$code$q'), headers: _headers)

          .timeout(const Duration(seconds: 5));

      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;

    } catch (e) {

      debugPrint('API DTC lookup offline: $e');

    }

    return null;

  }



  Future<List<dynamic>?> predict(int vehicleId, {int days = 30}) async {

    try {

      final r = await http

          .post(

            Uri.parse('$baseUrl/ml/predict'),

            headers: _headers,

            body: jsonEncode({'vehicle_id': vehicleId, 'days_of_data': days}),

          )

          .timeout(const Duration(seconds: 8));

      if (r.statusCode == 200) return jsonDecode(r.body) as List<dynamic>;

    } catch (e) {

      debugPrint('API predict offline: $e');

    }

    return null;

  }



  Future<bool> syncPush(List<Map<String, dynamic>> items) async {

    try {

      final r = await http.post(
        Uri.parse('$baseUrl/sync/push'),
        headers: _headers,
        body: jsonEncode({'items': items}),
      ).timeout(const Duration(seconds: 5));

      return r.statusCode == 200;

    } catch (_) {

      return false;

    }

  }



  Future<bool> registerFcmToken(String token, {String platform = 'android'}) async {

    try {

      final r = await http.post(

        Uri.parse('$baseUrl/notifications/fcm-token'),

        headers: _headers,

        body: jsonEncode({'token': token, 'platform': platform}),

      );

      return r.statusCode == 200;

    } catch (e) {

      debugPrint('FCM token register failed: $e');

      return false;

    }

  }



  Future<List<FleetAlert>> fetchAlerts({bool unreadOnly = false, String? severity}) async {

    try {

      final params = <String, String>{};

      if (unreadOnly) params['unread_only'] = 'true';

      if (severity != null) params['severity'] = severity;

      final q = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';

      final r = await http.get(

        Uri.parse('$baseUrl/notifications/alerts$q'),

        headers: _headers,

      );

      if (r.statusCode == 200) {

        return (jsonDecode(r.body) as List)

            .map((e) => FleetAlert.fromJson(e as Map<String, dynamic>))

            .toList();

      }

    } catch (e) {

      debugPrint('Fetch alerts offline: $e');

    }

    return [];

  }



  Future<void> markAlertRead(int id) async {

    try {

      await http.patch(

        Uri.parse('$baseUrl/notifications/alerts/$id/read'),

        headers: _headers,

      );

    } catch (_) {}

  }



  Future<List<dynamic>?> fetchFleetDashboard({int? scoreLt}) async {
    try {
      final q = scoreLt != null ? '?score_lt=$scoreLt' : '';
      final r = await http.get(
        Uri.parse('$baseUrl/fleet/dashboard$q'),
        headers: _headers,
      );
      if (r.statusCode == 200) return jsonDecode(r.body) as List<dynamic>;
    } catch (e) {
      debugPrint('Fleet dashboard offline: $e');
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchSubscriptionPlans() async {
    try {
      final r = await http
          .get(Uri.parse('$baseUrl/subscriptions/plans'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (r.statusCode == 200) {
        return (jsonDecode(r.body) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (e) {
      debugPrint('Subscription plans offline: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> fetchMySubscription() async {
    if (_token == null) return null;
    try {
      final r = await http
          .get(Uri.parse('$baseUrl/subscriptions/me'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Subscription me offline: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> verifySubscription(String planId) async {
    if (_token == null) return null;
    try {
      final r = await http
          .post(
            Uri.parse('$baseUrl/subscriptions/verify'),
            headers: _headers,
            body: jsonEncode({
              'plan_id': planId,
              'store': 'google_play',
              'receipt_token': 'dev-stub',
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Subscription verify failed: $e');
    }
    return null;
  }
}

