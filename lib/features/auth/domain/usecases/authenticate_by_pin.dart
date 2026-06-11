import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class AuthenticateByPin {
  const AuthenticateByPin(this._repository);
  final AuthRepository _repository;
  Future<Either<Failure, User?>> call(String pin) => _repository.authenticate(pin);
}
