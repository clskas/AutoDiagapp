import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'api_service.dart';

const _channelId = 'autodiag_alerts';

@pragma('vm:entry-point')
Future<void> fcmBackgroundMessageHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// FCM + notifications locales. Sur mobile avec Firebase, token réel ;
/// sinon flutter_local_notifications + token local de démo.
class FcmService {
  static final FcmService instance = FcmService._();
  FcmService._();

  final FlutterLocalNotificationsPlugin? _local =
      (Platform.isAndroid || Platform.isIOS) ? FlutterLocalNotificationsPlugin() : null;
  bool _initialized = false;
  bool _firebaseEnabled = false;
  String? _token;
  ApiService? _api;

  void bindApi(ApiService api) => _api = api;

  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> init() async {
    if (_initialized) return;
    if (_local != null) {
      try {
        const android = AndroidInitializationSettings('@mipmap/ic_launcher');
        const ios = DarwinInitializationSettings();
        await _local.initialize(
          const InitializationSettings(android: android, iOS: ios),
          onDidReceiveNotificationResponse: (_) {},
        );
        if (Platform.isAndroid) {
          await _local
              .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission();
        }
      } catch (_) {}
    }

    if (_isMobile) {
      try {
        await _setupFirebaseMessaging();
        _firebaseEnabled = true;
      } catch (_) {
        _firebaseEnabled = false;
      }
    }

    _token ??= 'local-${DateTime.now().millisecondsSinceEpoch}';
    _initialized = true;
  }

  Future<void> _setupFirebaseMessaging() async {
    final messaging = FirebaseMessaging.instance;

    if (Platform.isIOS) {
      await messaging.requestPermission(alert: true, badge: true, sound: true);
    }

    FirebaseMessaging.onBackgroundMessage(fcmBackgroundMessageHandler);

    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    final token = await messaging.getToken();
    if (token != null) {
      _token = token;
    }

    messaging.onTokenRefresh.listen((newToken) {
      _token = newToken;
      _registerToken(newToken);
    });
  }

  void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    showLocalNotification(
      title: notification.title ?? 'AutoDiag',
      body: notification.body ?? '',
    );
  }

  String _platformLabel() => Platform.isIOS ? 'ios' : 'android';

  Future<void> _registerToken(String token) async {
    if (_api == null) return;
    await _api!.registerFcmToken(token, platform: _platformLabel());
  }

  String? get token => _token;

  bool get usesFirebase => _firebaseEnabled;

  Future<void> subscribeDtcAlerts() async {
    if (!_initialized) await init();
  }

  Future<void> subscribeFleetAlerts() async {
    if (!_initialized) await init();
    if (_token != null) {
      await _registerToken(_token!);
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) await init();
    if (_local == null) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Alertes AutoDiag',
        channelDescription: 'Alertes DTC et flotte',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _local.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
    );
  }
}
