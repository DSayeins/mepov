import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/service/cashier_export_service.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';

class CashierRepositoryImpl implements CashierRepository {
  CashierRepositoryImpl({
    required CashierLocalDatasource localDatasource,
    required CashierExportService exportService,
  })  : _local = localDatasource,
        _export = exportService;

  final CashierLocalDatasource _local;
  final CashierExportService _export;

  @override
  Future<Either<Failure, List<CashierEntry>>> getAll({DateTime? from, DateTime? to}) async {
    try {
      return Right(await _local.getAll(from: from, to: to));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String>> export(List<CashierEntry> entries) async {
    try {
      return Right(await _export.exportToExcel(entries));
    } catch (_) {
      return const Left(UnknownFailure(message: AppTexts.cashierExportError));
    }
  }
}
