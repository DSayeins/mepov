import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class AuthenticateByCredentials {
  const AuthenticateByCredentials(this._repository);
  final AuthRepository _repository;
  Future<Either<Failure, User?>> call(String username, String password) =>
      _repository.authenticate(username, password);
}
