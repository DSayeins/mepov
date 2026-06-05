import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';

class GetExpenses {
  const GetExpenses(this._repository);
  final ExpenseRepository _repository;
  Future<Either<Failure, List<Expense>>> call() => _repository.getExpenses();
}
