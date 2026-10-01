import 'package:mepov/features/log/domain/models/activity_log.dart';

abstract class ActivityLogRepository {
  Future<List<ActivityLog>> getAll({int limit = 200});
}
