import 'package:bcrypt/bcrypt.dart';

class Hash {
  static String make(String password) {
    final salt = BCrypt.gensalt();
    return BCrypt.hashpw(password, salt);
  }
}
