import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/server/domain/repository/server_repository.dart';

class DeleteServer {
  const DeleteServer(this._repository);

  final ServerRepository _repository;

  Future<Either<Failure, Unit>> call(int id) => _repository.delete(id);
}
