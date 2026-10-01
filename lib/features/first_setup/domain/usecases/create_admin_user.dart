import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/first_setup/domain/repository/first_setup_repository.dart';

class CreateAdminUser {
  const CreateAdminUser(this._repository);
  final FirstSetupRepository _repository;
  Future<Either<Failure, void>> call({
    required String name,
    required String username,
    required String password,
  }) => _repository.createAdminUser(name: name, username: username, password: password);
}
