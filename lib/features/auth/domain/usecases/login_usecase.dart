import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/credential.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class LoginUsecase {
  const LoginUsecase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call(Credential credential) => _repository.login(credential);
}
