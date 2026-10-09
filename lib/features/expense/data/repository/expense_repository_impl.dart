import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/data/datasource/expense_local_datasource.dart';
import 'package:mepov/features/expense/data/service/expense_export_service.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl({required ExpenseLocalDatasource localDatasource, required ExpenseExportService exportService})
    : _local = localDatasource,
      _export = exportService;

  final ExpenseLocalDatasource _local;
  final ExpenseExportService _export;

  @override
  Future<Either<Failure, List<Expense>>> getAll() async {
    try {
      return Right(await _local.getAll());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(Expense expense) async {
    try {
      await _local.create(expense);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(Expense expense) async {
    try {
      await _local.update(expense);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      await _local.delete(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String>> export(List<Expense> expenses) async {
    try {
      return Right(await _export.exportToExcel(expenses));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, String>> exportCategorySummary(List<Expense> expenses) async {
    try {
      return Right(await _export.exportCategorySummary(expenses));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }
}
