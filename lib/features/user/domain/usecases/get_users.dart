import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class GetUsers {
  const GetUsers(this._repository);
  final UserRepository _repository;
  Future<Either<Failure, List<User>>> call() => _repository.getAll();
}
