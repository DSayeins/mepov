import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/data/datasource/user_local_datasource.dart';
import 'package:mepov/features/user/domain/repository/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl(this._local);

  final UserLocalDatasource _local;

  @override
  Future<Either<Failure, List<User>>> getAll() async {
    try {
      return Right(await _local.getAll());
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, User>> create(String name, String pin, UserRole role) async {
    try {
      return Right(await _local.create(name, pin, role));
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, User?>> authenticate(String pin) async {
    try {
      final user = await _local.authenticate(pin);
      if (user != null) await _local.createSession(user.id);
      return Right(user);
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(int id) async {
    try {
      await _local.delete(id);
      return const Right(unit);
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> hasUsers() async {
    try {
      return Right(await _local.hasUsers());
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }
}
