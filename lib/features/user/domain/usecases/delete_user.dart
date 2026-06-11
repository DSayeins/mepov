import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class DeleteUser {
  const DeleteUser(this._repository);
  final UserRepository _repository;
  Future<Either<Failure, Unit>> call(int id) => _repository.delete(id);
}
