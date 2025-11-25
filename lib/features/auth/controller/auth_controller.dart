import 'package:bcrypt/bcrypt.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/session.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/request/session_request.dart';
import 'package:mepov/cores/request/user_request.dart';

class AuthController {
  Future<User> initializeUser() async {
    final session = await SessionRequest.getLast();

    if (session == null) {
      throw CustomException(message: "Aucune session trouvée");
    }

    final nowDate = DateTime.now();

    if (nowDate.isAfter(session.time)) {
      throw CustomException(message: "La session a expirée");
    }

    return await UserRequest.getById(session.userId);
  }

  Future<User> login(Map<String, dynamic> credentials) async {
    final user = User.fromMap(credentials);

    final result = await UserRequest.login(user);

    if (result == null) {
      throw CustomException(message: "Vos informations sont incorrectes.");
    }

    final date = DateTime.now().add(const Duration(hours: 1));

    Session? session = await SessionRequest.getByUser(result.id);

    if (session == null) {
      session = Session(id: 0, userId: result.id, time: date);
      await SessionRequest.store(session);
    } else {
      await SessionRequest.update(session.copyWith(time: date));
    }

    return result;
  }

  Future<void> logout(int id) async {
    Session? session = await SessionRequest.getByUser(id);

    if (session != null) {
      await SessionRequest.delete(id);
    }
  }

  Future<void> store(User user) async {
    final isset = await UserRequest.getByUsername(user.username);

    if (isset != null) {
      throw CustomException(message: "Cet utilisateur existe deja.");
    }

    final password = _hash(user.password);
    await UserRequest.store(user.copyWith(password: password));
  }

  String _hash(String password) {
    final salt = BCrypt.gensalt();

    return BCrypt.hashpw(password, salt);
  }
}
