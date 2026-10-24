import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/client/data/datasource/client_local_datasource.dart';
import 'package:mepov/features/client/domain/repository/client_repository.dart';

class ClientRepositoryImpl implements ClientRepository {
  ClientRepositoryImpl({required ClientLocalDatasource localDatasource}) : _local = localDatasource;

  final ClientLocalDatasource _local;

  @override
  Future<Either<Failure, List<Client>>> getClients() async {
    try {
      return Right(await _local.getAll());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(Client dto) async {
    try {
      await _local.create(dto);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(Client dto) async {
    try {
      await _local.update(dto);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      if (await _local.hasCredits(id)) {
        return Left(ValidationFailure(message: AppTexts.clientDeleteBlockedByCredits));
      }
      await _local.delete(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
