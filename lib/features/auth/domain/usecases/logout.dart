import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class Logout {
  const Logout(this._repository);
  final AuthRepository _repository;
  Future<Either<Failure, Unit>> call() => _repository.logout();
}
