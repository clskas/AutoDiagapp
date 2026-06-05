import 'user.dart';

class AuthResult {
  final AppUser? user;
  final String? errorMessage;

  const AuthResult({this.user, this.errorMessage});

  bool get success => user != null;

  factory AuthResult.ok(AppUser user) => AuthResult(user: user);

  factory AuthResult.fail(String message) => AuthResult(errorMessage: message);
}
