import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/request/session_request.dart';
import 'package:mepov/cores/request/user_request.dart';

class UserController {
  Future<List<User>> getAll() async {
    return await UserRequest.getAll();
  }

  Future<void> store(Map<String, dynamic> data) async {
    final isset = await UserRequest.getByUsername(data['username']);

    if (isset != null) {
      throw CustomException(message: "Cet utilisateur existe deja.");
    }

    data['password'] = Hash.make(data['password']);

    await UserRequest.store(User.fromMap(data));
  }

  Future<void> update(User user) async {
    final isset = await UserRequest.getByUsername(user.username);

    if (isset != null && user.id != isset.id) {
      throw CustomException(message: "Le nom d'utilisateur a deja été attribuer.");
    }

    await UserRequest.update(user);
  }

  Future<void> delete(int id) async {
    final session = await SessionRequest.getByUser(id);

    if (session != null) {
      await SessionRequest.delete(session.id);
    }

    await UserRequest.delete(id);
  }
}
