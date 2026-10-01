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
    final clients = await _local.getAll();
    return Right(clients);
  }

  @override
  Future<Either<Failure, Unit>> create(Client dto) async {
    await _local.create(dto);
    return Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> update(Client dto) async {
    await _local.update(dto);
    return Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    if (await _local.hasCredits(id)) {
      return Left(ValidationFailure(message: AppTexts.clientDeleteBlockedByCredits));
    }
    await _local.delete(id);
    return const Right(unit);
  }
}
