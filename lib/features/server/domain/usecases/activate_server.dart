import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/server/domain/repository/server_repository.dart';

class ActivateServer {
  const ActivateServer(this._repository);

  final ServerRepository _repository;

  Future<Either<Failure, Unit>> call(int id) => _repository.activate(id);
}
