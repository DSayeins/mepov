import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class AuthenticateByPin {
  const AuthenticateByPin(this._repository);
  final UserRepository _repository;
  Future<Either<Failure, User?>> call(String pin) => _repository.authenticate(pin);
}
