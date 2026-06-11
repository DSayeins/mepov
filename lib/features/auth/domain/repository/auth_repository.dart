import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User?>> authenticate(String pin);
  Future<Either<Failure, Unit>> logout();
}
