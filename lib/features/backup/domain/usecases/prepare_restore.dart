import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class PrepareRestore {
  const PrepareRestore(this._repository);

  final BackupRepository _repository;

  Future<Either<Failure, String?>> call({String? path}) => _repository.prepareRestore(path: path);
}
