import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────
//  USER ROLE
// ─────────────────────────────────────────────

enum UserRole { admin, caissier }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'admin',
    UserRole.caissier => 'caissier',
  };

  static UserRole fromString(String value) => switch (value.toLowerCase().trim()) {
    'admin' => UserRole.admin,
    _ => UserRole.caissier,
  };
}

// ─────────────────────────────────────────────
//  USER MODEL
// ─────────────────────────────────────────────

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.password,
    required this.state,
    required this.role,
  });

  final int id;
  final String name;
  final String username;
  final String password;
  final bool state; // `state` renommé — plus explicite
  final UserRole role;

  // ── Helpers ───────────────────────────────
  bool get isAdmin => role == UserRole.admin;
  bool get isCaissier => role == UserRole.caissier;

  // ── Serialisation ─────────────────────────
  Map<String, dynamic> toMap() => {
    'name': name,
    'username': username,
    'password': password,
    'state': state,
    'role': role.label,
  };

  factory User.fromMap(Map<dynamic, dynamic> map) {
    return User(
      id: (map['id'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      username: (map['username'] ?? '') as String,
      password: (map['password'] ?? '') as String,
      state: (map['state'] ?? false) as bool,
      role: UserRoleX.fromString((map['role'] ?? '') as String),
    );
  }

  User copyWith({int? id, String? name, String? username, String? password, bool? state, UserRole? role}) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      password: password ?? this.password,
      state: state ?? this.state,
      role: role ?? this.role,
    );
  }

  // Le password est exclu des props — deux users
  // avec le même id sont identiques indépendamment
  // du hash stocké, et le password ne devrait pas
  // être comparé directement.
  @override
  List<Object> get props => [id, name, username, state, role];
}
