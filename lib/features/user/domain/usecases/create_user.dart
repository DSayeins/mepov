import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class CreateUser {
  const CreateUser(this._repository);
  final UserRepository _repository;
  Future<Either<Failure, User>> call(String name, String username, String password, UserRole role) =>
      _repository.create(name, username, password, role);
}
