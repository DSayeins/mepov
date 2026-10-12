import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/domain/repository/activity_log_repository.dart';

class ActivityLogRepositoryImpl implements ActivityLogRepository {
  const ActivityLogRepositoryImpl(this._datasource);

  final ActivityLogLocalDatasource _datasource;

  @override
  Future<Either<Failure, List<ActivityLog>>> getAll({int limit = 200}) async {
    try {
      return Right(await _datasource.getAll(limit: limit));
    } catch (_) {
      return const Left(DatabaseFailure(message: AppTexts.logLoadError));
    }
  }

  @override
  Future<Either<Failure, int>> purgeOlderThan(DateTime limit) async {
    try {
      return Right(await _datasource.deleteOlderThan(limit));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
