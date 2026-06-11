import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';

class GetCashier {
  GetCashier(this._repository);

  final CashierRepository _repository;

  Future<Either<Failure, List<CashierEntry>>> call() => _repository.getAll();
}
