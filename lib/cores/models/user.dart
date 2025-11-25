// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String username;
  final String password;
  final bool state;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.password,
    required this.state,
    required this.role,
  });

  User copyWith({int? id, String? name, String? username, String? password, bool? state, String? role}) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      password: password ?? this.password,
      state: state ?? this.state,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'name': name, 'username': username, 'password': password, 'state': state, 'role': role};
  }

  factory User.fromMap(Map<dynamic, dynamic> map) {
    return User(
      id: (map['id'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      username: (map['username'] ?? '') as String,
      password: (map['password'] ?? '') as String,
      state: (map['state'] ?? false) as bool,
      role: (map['role'] ?? '') as String,
    );
  }

  @override
  List<Object> get props {
    return [id, name, username, password, state, role];
  }
}
