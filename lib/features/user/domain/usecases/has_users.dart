import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class HasUsers {
  const HasUsers(this._repository);
  final UserRepository _repository;
  Future<Either<Failure, bool>> call() => _repository.hasUsers();
}
