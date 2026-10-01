import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/domain/repository/activity_log_repository.dart';

class GetActivityLogs {
  const GetActivityLogs(this._repository);

  final ActivityLogRepository _repository;

  Future<List<ActivityLog>> call({int limit = 200}) => _repository.getAll(limit: limit);
}
