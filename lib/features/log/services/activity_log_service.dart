import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:uuid/uuid.dart';

class ActivityLogService {
  const ActivityLogService(this._datasource, this._userService);

  final ActivityLogLocalDatasource _datasource;
  final UserService _userService;

  Future<void> log(ActivityAction action, {String? details, String? username}) async {
    await _datasource.insert(ActivityLog(
      id:        const Uuid().v4(),
      username:  username ?? _userService.name,
      action:    action,
      details:   details,
      createdAt: DateTime.now(),
    ));
  }
}
