import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../config/api_config.dart';
import '../models/auth_result.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _api;
  final StorageService _storage;

  AuthService(this._api, this._storage);

  static const _networkError =
      'Impossible de joindre le backend — vérifiez qu\'il est démarré sur l\'adresse indiquée dans Paramètres.';

  bool get isFirebaseAuthAvailable {
    if (kIsWeb) return false;
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<AppUser?> restoreSession() async {
    final token = _storage.getAuthToken();
    if (token == null) return null;
    _api.setToken(token);
    return fetchMe();
  }

  Future<AuthResult> login(String email, String password) async {
    try {
      final r = await http
          .post(
            Uri.parse('${_api.baseUrl}/auth/login'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {'username': email, 'password': password},
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 401) {
        return AuthResult.fail('Identifiants incorrects');
      }
      if (r.statusCode != 200) {
        return AuthResult.fail(_parseError(r) ?? 'Connexion refusée (${r.statusCode})');
      }
      final token = jsonDecode(r.body)['access_token'] as String;
      await _persistToken(token);
      final user = await fetchMe();
      if (user == null) return AuthResult.fail('Session invalide après connexion');
      return AuthResult.ok(user);
    } catch (_) {
      return AuthResult.fail(_networkError);
    }
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      final r = await http
          .post(
            Uri.parse('${_api.baseUrl}/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              'full_name': fullName,
              'role': role,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 400) {
        return AuthResult.fail(_parseError(r) ?? 'Email déjà utilisé ou données invalides');
      }
      if (r.statusCode != 200) {
        return AuthResult.fail(_parseError(r) ?? 'Inscription refusée (${r.statusCode})');
      }
      return login(email, password);
    } catch (_) {
      return AuthResult.fail(_networkError);
    }
  }

  Future<AuthResult> signInWithGoogle({
    String role = 'driver',
    String fullName = '',
  }) async {
    if (!isFirebaseAuthAvailable) {
      return AuthResult.fail(
        'Connexion Google non configurée. Vérifiez google-services.json et Firebase Console.',
      );
    }
    try {
      final googleUser = await GoogleSignIn(scopes: ['email']).signIn();
      if (googleUser == null) {
        return AuthResult.fail('Connexion Google annulée');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null) {
        return AuthResult.fail('Token Firebase introuvable après Google Sign-In');
      }
      return _exchangeFirebaseToken(
        idToken,
        role: role,
        fullName: fullName.isNotEmpty ? fullName : (googleUser.displayName ?? ''),
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_firebaseAuthError(e, provider: 'Google'));
    } catch (e) {
      return AuthResult.fail(_socialError('Google', e));
    }
  }

  Future<AuthResult> signInWithApple({
    String role = 'driver',
    String fullName = '',
  }) async {
    if (!isFirebaseAuthAvailable) {
      return AuthResult.fail(_appleNotConfiguredMessage());
    }
    try {
      UserCredential userCredential;
      String? appleName;

      if (Platform.isIOS) {
        final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
        );
        final oauthCredential = OAuthProvider('apple.com').credential(
          idToken: appleCredential.identityToken,
          accessToken: appleCredential.authorizationCode,
        );
        userCredential = await FirebaseAuth.instance.signInWithCredential(oauthCredential);
        appleName = _appleDisplayName(appleCredential);
      } else if (Platform.isAndroid) {
        final provider = AppleAuthProvider();
        provider.addScope('email');
        provider.addScope('name');
        userCredential = await FirebaseAuth.instance.signInWithProvider(provider);
      } else {
        return AuthResult.fail('Connexion Apple non disponible sur cette plateforme');
      }

      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null) {
        return AuthResult.fail('Token Firebase introuvable après Apple Sign-In');
      }
      return _exchangeFirebaseToken(
        idToken,
        role: role,
        fullName: fullName.isNotEmpty
            ? fullName
            : (appleName ?? userCredential.user?.displayName ?? ''),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return AuthResult.fail('Connexion Apple annulée');
      }
      return AuthResult.fail('Connexion Apple refusée (${e.code.name})');
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_firebaseAuthError(e, provider: 'Apple'));
    } catch (e) {
      return AuthResult.fail(_socialError('Apple', e));
    }
  }

  Future<AuthResult> _exchangeFirebaseToken(
    String idToken, {
    String role = 'driver',
    String fullName = '',
  }) async {
    try {
      final r = await http
          .post(
            Uri.parse('${_api.baseUrl}/auth/firebase'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id_token': idToken,
              'role': role,
              'full_name': fullName,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 401) {
        return AuthResult.fail(_parseError(r) ?? 'Token Firebase refusé par le serveur');
      }
      if (r.statusCode == 400) {
        return AuthResult.fail(_parseError(r) ?? 'Compte social invalide');
      }
      if (r.statusCode == 404) {
        return AuthResult.fail(await _diagnoseMissingFirebaseEndpoint());
      }
      if (r.statusCode != 200) {
        return AuthResult.fail(_parseError(r) ?? 'Connexion sociale refusée (${r.statusCode})');
      }
      final token = jsonDecode(r.body)['access_token'] as String;
      await _persistToken(token);
      final user = await fetchMe();
      if (user == null) return AuthResult.fail('Session invalide après connexion sociale');
      return AuthResult.ok(user);
    } catch (_) {
      return AuthResult.fail(_networkError);
    }
  }

  Future<String> _diagnoseMissingFirebaseEndpoint() async {
    final probe = await _api.testConnection();
    if (probe.ok) {
      return 'Backend joignable mais endpoint connexion Google/Apple absent — '
          'redémarrez uvicorn avec la dernière version sur ${ApiConfig.displayHost(_api.baseUrl)}';
    }
    return probe.message;
  }

  String? _appleDisplayName(AuthorizationCredentialAppleID credential) {
    final parts = <String>[
      if (credential.givenName != null && credential.givenName!.isNotEmpty) credential.givenName!,
      if (credential.familyName != null && credential.familyName!.isNotEmpty) credential.familyName!,
    ];
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }

  String _appleNotConfiguredMessage() {
    if (Platform.isAndroid) {
      return 'Connexion Apple non configurée sur Android.\n'
          'Firebase Console → Authentication → Sign-in method → Apple → Activer, '
          'puis configurer un Services ID Apple Developer (OAuth) avec l\'URL de redirection Firebase.';
    }
    return 'Connexion Apple non configurée.\n'
        'Firebase Console → Authentication → Sign-in method → Apple → Activer, '
        'et ajouter la capability Sign in with Apple dans Xcode.';
  }

  String _firebaseAuthError(FirebaseAuthException e, {String provider = 'connexion'}) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'Un compte existe déjà avec cet email via un autre mode de connexion';
      case 'invalid-credential':
        return 'Identifiants $provider invalides — vérifiez la configuration Firebase';
      case 'operation-not-allowed':
        return _operationNotAllowedMessage(provider);
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      default:
        return 'Erreur Firebase Auth : ${e.message ?? e.code}';
    }
  }

  String _operationNotAllowedMessage(String provider) {
    if (provider == 'Apple') {
      if (Platform.isAndroid) {
        return 'Apple Sign-In n\'est pas activé ou mal configuré.\n\n'
            '1. Firebase Console → Authentication → Sign-in method → Apple → Activer\n'
            '2. Apple Developer (compte payant) → Identifiers → Services ID\n'
            '3. Domaine : votre-projet.firebaseapp.com\n'
            '4. URL de retour : https://votre-projet.firebaseapp.com/__/auth/handler\n'
            '5. Saisir Services ID, Team ID et clé .p8 dans Firebase\n\n'
            'Sur iOS, activez aussi Sign in with Apple dans Xcode. '
            'Sinon, utilisez Google ou email/mot de passe.';
      }
      return 'Apple Sign-In n\'est pas activé dans Firebase Console.\n\n'
          '1. Firebase Console → Authentication → Sign-in method → Apple → Activer\n'
          '2. Xcode → Runner → Signing & Capabilities → Sign in with Apple\n'
          '3. Vérifier GoogleService-Info.plist dans ios/Runner/';
    }
    return 'Connexion $provider non activée.\n'
        'Firebase Console → Authentication → Sign-in method → $provider → Activer.';
  }

  String _socialError(String provider, Object error) {
    if (kDebugMode) {
      return 'Échec $provider : $error';
    }
    return 'Échec de la connexion $provider. Réessayez ou utilisez email/mot de passe.';
  }

  String _friendlyApiDetail(String detail) {
    final lower = detail.toLowerCase();
    if (lower == 'not found') {
      return 'Backend joignable mais route API introuvable — redémarrez uvicorn avec la dernière version';
    }
    return detail;
  }

  String? _parseError(http.Response r) {
    try {
      final body = jsonDecode(r.body);
      if (body is Map && body['detail'] != null) {
        final detail = body['detail'];
        if (detail is String) return _friendlyApiDetail(detail);
        if (detail is List && detail.isNotEmpty) {
          return detail.first['msg']?.toString();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<AppUser?> fetchMe() async {
    try {
      final r = await http.get(
        Uri.parse('${_api.baseUrl}/auth/me'),
        headers: _api.headers,
      ).timeout(const Duration(seconds: 3));
      if (r.statusCode != 200) return null;
      final user = AppUser.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
      await _storage.saveUser(user);
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      if (isFirebaseAuthAvailable) {
        await GoogleSignIn().signOut();
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
    _api.setToken(null);
    await _storage.clearAuth();
  }

  Future<void> _persistToken(String token) async {
    _api.setToken(token);
    await _storage.saveAuthToken(token);
  }
}
