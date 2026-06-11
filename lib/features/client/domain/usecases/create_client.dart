import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/client/domain/repository/client_repository.dart';

class CreateClient {
  const CreateClient(this._repository);

  final ClientRepository _repository;

  Future<Either<Failure, Unit>> call(Client client) => _repository.create(client);
}
