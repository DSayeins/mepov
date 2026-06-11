import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense_category.dart';

abstract class ExpenseCategoryRepository {
  Future<Either<Failure, List<ExpenseCategory>>> getAll();
  Future<Either<Failure, Unit>> create(ExpenseCategory category);
  Future<Either<Failure, Unit>> update(ExpenseCategory category);
  Future<Either<Failure, Unit>> delete(String id);
}
