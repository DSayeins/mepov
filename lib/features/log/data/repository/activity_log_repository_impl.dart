import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/domain/repository/activity_log_repository.dart';

class ActivityLogRepositoryImpl implements ActivityLogRepository {
  const ActivityLogRepositoryImpl(this._datasource);

  final ActivityLogLocalDatasource _datasource;

  @override
  Future<List<ActivityLog>> getAll({int limit = 200}) => _datasource.getAll(limit: limit);
}
