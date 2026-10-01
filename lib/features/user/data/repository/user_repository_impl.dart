import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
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
  Future<Either<Failure, User>> create(String name, String username, String password, UserRole role) async {
    try {
      if (role == UserRole.admin) {
        final users = await _local.getAll();
        if (users.any((u) => u.role == UserRole.admin)) {
          return const Left(ValidationFailure(message: AppTexts.userAdminUnique));
        }
      }
      return Right(await _local.create(name, username, password, role));
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(int id, String name, String username, UserRole role, {String? password}) async {
    try {
      await _local.update(id, name, username, role, password: password);
      return const Right(unit);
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
