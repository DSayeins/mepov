import 'package:mepov/cores/models/user.dart';

class UserService {
  int? _id;
  UserRole? _role;
  String? _name;

  int? get id => _id;
  UserRole? get role => _role;
  String? get name => _name;

  bool get isAdmin => _role == UserRole.admin;

  void set(String name, UserRole role, {int? id}) {
    _id = id;
    _name = name;
    _role = role;
  }

  void clear() {
    _id = null;
    _name = null;
    _role = null;
  }
}
