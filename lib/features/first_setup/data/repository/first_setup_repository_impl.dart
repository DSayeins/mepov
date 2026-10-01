import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/first_setup/data/datasource/first_setup_local_datasource.dart';
import 'package:mepov/features/first_setup/domain/repository/first_setup_repository.dart';

class FirstSetupRepositoryImpl implements FirstSetupRepository {
  const FirstSetupRepositoryImpl(this._datasource);

  final FirstSetupLocalDatasource _datasource;

  @override
  Future<Either<Failure, void>> createAdminUser({
    required String name,
    required String username,
    required String password,
  }) async {
    try {
      await _datasource.createAdminUser(name, username, password);
      return const Right(null);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveServer(Server server) async {
    try {
      await _datasource.saveServer(server);
      return const Right(null);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveShop(Shop shop) async {
    try {
      await _datasource.saveShop(shop);
      return const Right(null);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> markConfigured() async {
    try {
      await _datasource.markConfigured();
      return const Right(null);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
