import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/features/server/domain/repository/server_repository.dart';

class GetActiveServer {
  const GetActiveServer(this._repository);

  final ServerRepository _repository;

  Future<Either<Failure, Server?>> call() => _repository.getActiveServer();
}
