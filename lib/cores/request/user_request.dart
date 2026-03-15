import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart';
import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/user.dart';

class UserRequest extends BaseRequest<User> {
  UserRequest() : super(table: 'users', fromMap: User.fromMap);

  // ─────────────────────────────────────────────
  //  LOGIN
  // ─────────────────────────────────────────────

  /// Retourne l'utilisateur si les identifiants sont valides, sinon null.
  Future<User?> login(String username, String password) async {
    debugPrint('┌─────────────────────────────────────────');
    debugPrint('│  UserRequest.login()');
    debugPrint('│  Username: $username');
    debugPrint('├─────────────────────────────────────────');

    return run((db) async {
      debugPrint('│  [1] Recherche utilisateur en base...');
      final result = await db.getOne(table: table, where: {'username': username});

      if (result.isEmpty) {
        debugPrint('│  [2] ❌ Utilisateur non trouvé');
        debugPrint('└─────────────────────────────────────────');
        return null;
      }

      debugPrint('│  [2] ✓ Utilisateur trouvé');
      final user = User.fromMap(result);

      debugPrint('│  [3] Vérification du mot de passe...');
      final isValid = BCrypt.checkpw(password, user.password);

      if (!isValid) {
        debugPrint('│  [4] ❌ Mot de passe incorrect');
        debugPrint('└─────────────────────────────────────────');
        return null;
      }

      debugPrint('│  [4] ✓ Mot de passe valide');
      debugPrint('│  [5] ✓ Login réussi → ${user.username} (${user.role})');
      debugPrint('└─────────────────────────────────────────');
      return user;
    });
  }

  // ─────────────────────────────────────────────
  //  GET BY USERNAME
  // ─────────────────────────────────────────────

  Future<User?> getByUsername(String username) async {
    debugPrint('┌─────────────────────────────────────────');
    debugPrint('│  UserRequest.getByUsername()');
    debugPrint('│  Username: $username');
    debugPrint('├─────────────────────────────────────────');

    return run((db) async {
      debugPrint('│  [1] Recherche utilisateur...');
      final result = await db.getOne(table: table, where: {'username': username});

      if (result.isEmpty) {
        debugPrint('│  [2] ❌ Utilisateur non trouvé');
        debugPrint('└─────────────────────────────────────────');
        return null;
      }

      debugPrint('│  [2] ✓ Utilisateur trouvé');
      debugPrint('└─────────────────────────────────────────');
      return User.fromMap(result);
    });
  }

  // ─────────────────────────────────────────────
  //  GET SESSION
  // ─────────────────────────────────────────────

  /// Retourne l'utilisateur de la session active (via la table sessions), ou null si aucune session.
  Future<User?> getSession() async {
    debugPrint('┌─────────────────────────────────────────');
    debugPrint('│  UserRequest.getSession()');
    debugPrint('├─────────────────────────────────────────');

    return run((db) async {
      debugPrint('│  [1] Recherche session active (JOIN sessions)...');
      final result = await db.query(
        'SELECT users.* FROM users '
        'INNER JOIN sessions ON sessions.userId = users.id '
        'ORDER BY sessions.id DESC LIMIT 1',
      );

      final rows = result.rows as List;
      if (rows.isEmpty) {
        debugPrint('│  [2] ❌ Aucune session active');
        debugPrint('└─────────────────────────────────────────');
        return null;
      }

      final user = User.fromMap(Map<String, dynamic>.from(rows.first as Map));
      debugPrint('│  [2] ✓ Session trouvée → ${user.username} (${user.role})');
      debugPrint('└─────────────────────────────────────────');
      return user;
    });
  }
}
