import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class StageRestore {
  const StageRestore(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, Unit>> call(String path) => _repository.stageRestore(path);
}
