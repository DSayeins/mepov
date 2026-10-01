import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class UpdateUser {
  const UpdateUser(this._repository);
  final UserRepository _repository;
  Future<Either<Failure, Unit>> call(
    int id,
    String name,
    String username,
    UserRole role, {
    String? password,
  }) => _repository.update(id, name, username, role, password: password);
}
