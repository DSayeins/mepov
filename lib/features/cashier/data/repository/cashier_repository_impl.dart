import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';

class CashierRepositoryImpl implements CashierRepository {
  CashierRepositoryImpl({required CashierLocalDatasource localDatasource}) : _local = localDatasource;

  final CashierLocalDatasource _local;

  @override
  Future<Either<Failure, List<CashierEntry>>> getAll() async {
    try {
      return Right(await _local.getAll());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, String>> export(List<CashierEntry> entries) async {
    throw UnimplementedError();
  }
}
