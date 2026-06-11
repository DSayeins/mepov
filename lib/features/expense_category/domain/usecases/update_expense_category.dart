import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/features/expense_category/domain/repository/expense_category_repository.dart';

class UpdateExpenseCategory {
  const UpdateExpenseCategory(this._repository);
  final ExpenseCategoryRepository _repository;
  Future<Either<Failure, Unit>> call(ExpenseCategory category) => _repository.update(category);
}
