class AppUser {
  final int id;
  final String email;
  final String fullName;
  final String role;

  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  bool get isMechanic => role == 'mechanic';
  bool get isFleetManager => role == 'fleet';
  bool get isDriver => role == 'driver';
  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as int,
        email: j['email'] as String,
        fullName: j['full_name'] as String? ?? '',
        role: j['role'] as String? ?? 'driver',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'role': role,
      };
}
