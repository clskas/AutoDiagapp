import 'package:flutter/foundation.dart';
import '../models/auth_result.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../services/fcm_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _auth;
  final SyncService _sync;
  AppUser? _user;
  bool _loading = false;
  String? _error;

  AuthProvider(this._auth, this._sync);

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isMechanic => _user?.isMechanic ?? false;
  bool get isFleetManager => _user?.isFleetManager ?? false;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isDriver => _user == null || _user!.isDriver;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    _user = await _auth.restoreSession();
    if (_user != null) {
      await _sync.flush();
      if (_user!.isFleetManager) {
        await FcmService.instance.subscribeFleetAlerts();
      }
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _auth.login(email, password);
    _loading = false;
    if (!result.success) {
      _error = result.errorMessage;
      notifyListeners();
      return false;
    }
    _user = result.user;
    await _sync.flush();
    if (_user!.isFleetManager) {
      await FcmService.instance.subscribeFleetAlerts();
    }
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _auth.register(
      email: email,
      password: password,
      fullName: fullName,
      role: role,
    );
    _loading = false;
    if (!result.success) {
      _error = result.errorMessage;
      notifyListeners();
      return false;
    }
    _user = result.user;
    notifyListeners();
    return true;
  }

  Future<bool> signInWithGoogle({String role = 'driver', String fullName = ''}) async {
    return _socialSignIn(
      () => _auth.signInWithGoogle(role: role, fullName: fullName),
    );
  }

  Future<bool> signInWithApple({String role = 'driver', String fullName = ''}) async {
    return _socialSignIn(
      () => _auth.signInWithApple(role: role, fullName: fullName),
    );
  }

  Future<bool> _socialSignIn(Future<AuthResult> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await action();
    _loading = false;
    if (!result.success) {
      _error = result.errorMessage;
      notifyListeners();
      return false;
    }
    _user = result.user;
    await _sync.flush();
    if (_user!.isFleetManager) {
      await FcmService.instance.subscribeFleetAlerts();
    }
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _auth.logout();
    _user = null;
    notifyListeners();
  }
}
