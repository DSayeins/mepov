import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class GetAutoBackups {
  const GetAutoBackups(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, List<BackupFile>>> call() => _repository.getAutoBackups();
}
