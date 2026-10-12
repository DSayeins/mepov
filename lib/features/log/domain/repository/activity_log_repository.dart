import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';

abstract class ActivityLogRepository {
  Future<Either<Failure, List<ActivityLog>>> getAll({int limit = 200});

  /// Supprime les entrées antérieures à [limit] ; renvoie le nombre de lignes supprimées.
  Future<Either<Failure, int>> purgeOlderThan(DateTime limit);
}
