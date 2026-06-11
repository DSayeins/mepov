import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/features/first_setup/domain/repository/first_setup_repository.dart';

class SaveServer {
  const SaveServer(this._repository);
  final FirstSetupRepository _repository;
  Future<Either<Failure, void>> call(Server server) => _repository.saveServer(server);
}
