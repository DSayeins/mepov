import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/features/server/data/datasource/server_local_datasource.dart';
import 'package:mepov/features/server/domain/repository/server_repository.dart';

class ServerRepositoryImpl implements ServerRepository {
  ServerRepositoryImpl({required ServerLocalDatasource datasource}) : _datasource = datasource;

  final ServerLocalDatasource _datasource;

  @override
  Future<Either<Failure, Server?>> getActiveServer() async {
    try {
      final server = await _datasource.getActiveServer();
      return Right(server);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Server>>> getAll() async {
    try {
      final servers = await _datasource.getAll();
      return Right(servers);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> add(Server server) async {
    try {
      await _datasource.add(server);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> activate(int id) async {
    try {
      await _datasource.activate(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(Server server) async {
    try {
      await _datasource.update(server);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(int id) async {
    try {
      await _datasource.delete(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
