import 'package:dartz/dartz.dart';
import 'package:mepov/cores/dtos/expense_dto.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';

abstract class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getExpenses();
  Future<Either<Failure, Expense>> createExpense(ExpenseDto dto);
  Future<Either<Failure, Expense>> updateExpense(int id, ExpenseDto dto);
  Future<Either<Failure, void>> deleteExpense(int id);
}
