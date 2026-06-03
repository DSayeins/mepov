import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/features/server/domain/repository/server_repository.dart';

class UpdateServer {
  const UpdateServer(this._repository);

  final ServerRepository _repository;

  Future<Either<Failure, Unit>> call(Server server) => _repository.update(server);
}
