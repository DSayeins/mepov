import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/expense_category/domain/repository/expense_category_repository.dart';

class DeleteExpenseCategory {
  const DeleteExpenseCategory(this._repository);
  final ExpenseCategoryRepository _repository;
  Future<Either<Failure, Unit>> call(String id) => _repository.delete(id);
}
