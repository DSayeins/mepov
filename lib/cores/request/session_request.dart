import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/session.dart';

// ─────────────────────────────────────────────
//  SESSION REQUEST
//  Gestion des sessions utilisateurs en BDD
// ─────────────────────────────────────────────

class SessionRequest extends BaseRequest<Session> {
  SessionRequest() : super(table: 'sessions', fromMap: Session.fromMap);

  // ─────────────────────────────────────────────
  //  GET BY USER
  // ─────────────────────────────────────────────

  /// Retourne la session active d'un utilisateur.
  Future<Session?> getByUser(int userId) async {
    return run((db) async {
      final result = await db.getOne(table: table, where: {'userId': userId});
      return result.isNotEmpty ? Session.fromMap(result) : null;
    });
  }

  // ─────────────────────────────────────────────
  //  GET LAST
  // ─────────────────────────────────────────────

  /// Retourne la dernière session créée (tous utilisateurs).
  @override
  Future<Session?> getLast() async {
    return run((db) async {
      final result = await db.getOne(table: table, order: 'id DESC');
      return result.isNotEmpty ? Session.fromMap(result) : null;
    });
  }

  // ─────────────────────────────────────────────
  //  DELETE ALL
  // ─────────────────────────────────────────────

  /// Supprime toutes les sessions actives.
  Future<void> deleteAll() => rawExecute('DELETE FROM `$table`');
}
