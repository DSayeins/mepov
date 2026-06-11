import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/features/expense_category/data/datasource/expense_category_local_datasource.dart';
import 'package:mepov/features/expense_category/domain/repository/expense_category_repository.dart';

class ExpenseCategoryRepositoryImpl implements ExpenseCategoryRepository {
  const ExpenseCategoryRepositoryImpl(this._datasource);

  final ExpenseCategoryLocalDatasource _datasource;

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getAll() async {
    try {
      return Right(await _datasource.getAll());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(ExpenseCategory category) async {
    try {
      await _datasource.create(category);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(ExpenseCategory category) async {
    try {
      await _datasource.update(category);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      await _datasource.delete(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
