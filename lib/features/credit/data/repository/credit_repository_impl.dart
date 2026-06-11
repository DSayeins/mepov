import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/credit/data/datasource/credit_local_datasource.dart';
import 'package:mepov/features/credit/data/services/credit_export_service.dart';
import 'package:mepov/features/credit/domain/repository/credit_repository.dart';

class CreditRepositoryImpl implements CreditRepository {
  CreditRepositoryImpl({required CreditLocalDatasource localDatasource, required CreditExportService exportService})
    : _local = localDatasource,
      _export = exportService;

  final CreditLocalDatasource _local;
  final CreditExportService _export;

  @override
  Future<Either<Failure, List<Client>>> getCredits() async {
    final clients = await _local.getAll();
    return Right(clients);
  }

  @override
  Future<Either<Failure, String>> exportCredits(Client client) async {
    try {
      return Right(await _export.exportClient(client));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }
}
