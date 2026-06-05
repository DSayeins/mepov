import 'package:dartz/dartz.dart';
import 'package:mepov/cores/dtos/expense_dto.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/repository/expense_repository.dart';

class UpdateExpense {
  const UpdateExpense(this._repository);
  final ExpenseRepository _repository;
  Future<Either<Failure, Expense>> call(int id, ExpenseDto dto) => _repository.updateExpense(id, dto);
}
