import 'package:equatable/equatable.dart';

enum UserRole {
  admin,
  cashier,
  manager;

  static UserRole fromDb(String value) => switch (value) {
    'admin'   => UserRole.admin,
    'cashier' => UserRole.cashier,
    'manager' => UserRole.manager,
    _         => throw ArgumentError('UserRole inconnu : $value'),
  };

  String toDb() => name;
}

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.passwordHash,
    required this.role,
  });

  final int id;
  final String name;
  final String username;
  final String passwordHash;
  final UserRole role;

  factory User.fromMap(Map<String, dynamic> map) => User(
    id:           map['id'] as int,
    name:         map['name'] as String,
    username:     map['username'] as String,
    passwordHash: map['password_hash'] as String,
    role:         UserRole.fromDb(map['role'] as String),
  );

  Map<String, dynamic> toMap() => {
    'name':          name,
    'username':      username,
    'password_hash': passwordHash,
    'role':          role.toDb(),
  };

  @override
  List<Object> get props => [id, name, username, role];
}
