import 'package:mepov/cores/models/user.dart';

class UserService {
  UserRole? _role;
  String? _name;

  UserRole? get role => _role;
  String? get name => _name;

  bool get isAdmin => _role == UserRole.admin;

  void set(String name, UserRole role) {
    _name = name;
    _role = role;
  }

  void clear() {
    _name = null;
    _role = null;
  }
}
