import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class CreateAutoBackup {
  const CreateAutoBackup(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, String>> call() => _repository.createAutoBackup();
}
