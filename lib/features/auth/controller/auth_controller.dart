import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/session.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/request/session_request.dart';
import 'package:mepov/cores/request/user_request.dart';

// ─────────────────────────────────────────────
//  AUTH CONTROLLER
// ─────────────────────────────────────────────

class AuthController {
  final _userRequest = UserRequest();
  final _sessionRequest = SessionRequest();

  /// Récupère la session active si elle existe
  Future<User?> getSession() async {
    return await _userRequest.getSession();
  }

  /// Authentifie l'utilisateur et crée une session
  Future<User> login(Map<String, dynamic> credentials) async {
    final username = credentials['username'] as String;
    final password = credentials['password'] as String;

    final result = await _userRequest.login(username, password);

    if (result == null) {
      throw CustomException(message: "Vos informations sont incorrectes.");
    }

    final date = DateTime.now().add(const Duration(hours: 1));

    // Supprime toutes les sessions actives (une seule session à la fois)
    await _sessionRequest.deleteAll();

    final session = Session(id: 0, userId: result.id, time: date);
    await _sessionRequest.store(session.toMap());

    return result;
  }

  /// Déconnecte l'utilisateur et supprime la session
  Future<void> logout(int id) async {
    final session = await _sessionRequest.getByUser(id);
    if (session != null) {
      await _sessionRequest.delete(session.id);
    }
  }

  /// Crée un nouvel utilisateur (admin only)
  Future<void> store(User user) async {
    final isset = await _userRequest.getByUsername(user.username);

    if (isset != null) {
      throw CustomException(message: "Cet utilisateur existe deja.");
    }

    final password = Hash.make(user.password);
    final userMap = user.toMap();
    userMap['password'] = password;
    await _userRequest.store(userMap);
  }
}
