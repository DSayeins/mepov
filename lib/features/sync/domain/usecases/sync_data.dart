import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/sync/sync_result.dart';
import 'package:mepov/features/sync/domain/repository/sync_repository.dart';

class SyncData {
  const SyncData(this._repository);

  final SyncRepository _repository;

  Future<Either<Failure, SyncResult>> call() => _repository.sync();
}
