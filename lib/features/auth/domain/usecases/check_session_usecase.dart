import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class CheckSessionUsecase {
  const CheckSessionUsecase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.hasSession();
}
