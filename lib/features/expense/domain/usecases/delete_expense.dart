import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';

class DeleteExpense {
  const DeleteExpense(this._repository);
  final ExpenseRepository _repository;
  Future<Either<Failure, void>> call(int id) => _repository.deleteExpense(id);
}
