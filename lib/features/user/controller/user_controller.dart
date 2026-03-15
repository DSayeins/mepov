import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/request/session_request.dart';
import 'package:mepov/cores/request/user_request.dart';

// ─────────────────────────────────────────────
//  USER CONTROLLER
// ─────────────────────────────────────────────

class UserController {
  final _userRequest = UserRequest();
  final _sessionRequest = SessionRequest();

  /// Retourne tous les utilisateurs
  Future<List<User>> getAll() async {
    return await _userRequest.getAll();
  }

  /// Crée un nouvel utilisateur
  Future<void> store(Map<String, dynamic> data) async {
    final isset = await _userRequest.getByUsername(data['username']);

    if (isset != null) {
      throw CustomException(message: "Cet utilisateur existe deja.");
    }

    data['password'] = Hash.make(data['password']);
    await _userRequest.store(data);
  }

  /// Met à jour un utilisateur
  Future<void> update(User user) async {
    final isset = await _userRequest.getByUsername(user.username);

    if (isset != null && user.id != isset.id) {
      throw CustomException(message: "Le nom d'utilisateur a deja été attribuer.");
    }

    await _userRequest.update(user.id, user.toMap());
  }

  /// Supprime un utilisateur et sa session associée
  Future<void> delete(int id) async {
    final session = await _sessionRequest.getByUser(id);

    if (session != null) {
      await _sessionRequest.delete(session.id);
    }

    await _userRequest.delete(id);
  }
}
