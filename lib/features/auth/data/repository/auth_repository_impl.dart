import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/data/datasource/auth_local_datasource.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._local);

  final AuthLocalDatasource _local;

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
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _local.clearSession();
      return const Right(unit);
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }
}
