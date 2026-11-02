import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';

class GetCashier {
  GetCashier(this._repository);

  final CashierRepository _repository;

  Future<Either<Failure, CashierHistory>> call({DateTime? from, DateTime? to}) =>
      _repository.getHistory(from: from, to: to);
}
