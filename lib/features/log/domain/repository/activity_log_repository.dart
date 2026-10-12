import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';

abstract class ActivityLogRepository {
  Future<Either<Failure, List<ActivityLog>>> getAll({int limit = 200});
}
