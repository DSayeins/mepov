import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/sync/sync_result.dart';
import 'package:mepov/cores/sync/sync_service.dart';
import 'package:mepov/features/sync/domain/repository/sync_repository.dart';

class SyncRepositoryImpl implements SyncRepository {
  const SyncRepositoryImpl({required SyncService syncService})
      : _syncService = syncService;

  final SyncService _syncService;

  @override
  Future<Either<Failure, SyncResult>> sync() async {
    try {
      final result = await _syncService.replay();
      return Right(result);
    } catch (_) {
      return Left(UnknownFailure());
    }
  }
}
