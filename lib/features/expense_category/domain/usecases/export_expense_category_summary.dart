import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';

class ExportExpenseCategorySummary {
  const ExportExpenseCategorySummary(this._repository);

  final ExpenseRepository _repository;

  Future<Either<Failure, String>> call(List<Expense> expenses) =>
      _repository.exportCategorySummary(expenses);
}
