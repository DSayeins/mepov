import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/dtos/expense_dto.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/expense/data/datasource/expense_local_datasource.dart';
import 'package:mepov/features/expense/data/datasource/expense_remote_datasource.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl({
    required ExpenseRemoteDatasource remoteDatasource,
    required ExpenseLocalDatasource localDatasource,
  })  : _remote = remoteDatasource,
        _local  = localDatasource;

  final ExpenseRemoteDatasource _remote;
  final ExpenseLocalDatasource  _local;

  @override
  Future<Either<Failure, List<Expense>>> getExpenses() async {
    try {
      final expenses = await _remote.getAll();
      await _local.saveAll(expenses);
      return Right(expenses);
    } on DioException catch (e) {
      try {
        final cached = await _local.getAll();
        if (cached.isNotEmpty) return Right(cached);
      } catch (_) {}
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Expense>> createExpense(ExpenseDto dto) async {
    try {
      return Right(await _remote.create(dto));
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Expense>> updateExpense(int id, ExpenseDto dto) async {
    try {
      return Right(await _remote.update(id, dto));
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(int id) async {
    try {
      await _remote.destroy(id);
      await _local.delete(id);
      return const Right(null);
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }
}
