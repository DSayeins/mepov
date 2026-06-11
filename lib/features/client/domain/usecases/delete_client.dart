import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/client/domain/repository/client_repository.dart';

class DeleteClient {
  const DeleteClient(this._repository);

  final ClientRepository _repository;

  Future<Either<Failure, Unit>> call(String id) => _repository.delete(id);
}
