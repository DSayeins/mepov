import 'package:flutter/foundation.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:uuid/uuid.dart';

class ActivityLogService {
  const ActivityLogService(this._datasource, this._userService);

  final ActivityLogLocalDatasource _datasource;
  final UserService _userService;

  /// Ne lève jamais : le journal ne doit pas faire échouer l'opération journalisée,
  /// et les appelants n'attendent pas le résultat.
  /// [username] et [userId] remplacent l'utilisateur de `UserService` quand celui-ci n'est pas encore
  /// renseigné (connexion).
  Future<void> log(ActivityAction action, {String? details, String? username, int? userId}) async {
    try {
      await _datasource.insert(ActivityLog(
        id:        const Uuid().v4(),
        userId:    (userId ?? _userService.id)?.toString(),
        username:  username ?? _userService.name,
        action:    action,
        details:   details,
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('[ActivityLogService] Entrée non enregistrée (${action.name}) : $e');
    }
  }
}
