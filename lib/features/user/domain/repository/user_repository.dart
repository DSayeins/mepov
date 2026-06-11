import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';

abstract class UserRepository {
  Future<Either<Failure, List<User>>> getAll();
  Future<Either<Failure, User>> create(String name, String pin, UserRole role);
  Future<Either<Failure, User?>> authenticate(String pin);
  Future<Either<Failure, Unit>> delete(int id);
  Future<Either<Failure, bool>> hasUsers();
}
