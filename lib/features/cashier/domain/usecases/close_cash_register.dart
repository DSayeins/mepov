import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/features/cashier/domain/repository/closure_repository.dart';

class CloseCashRegister {
  CloseCashRegister(this._repository);

  final ClosureRepository _repository;

  Future<Either<Failure, CashierClosure>> call({required int counted, ClosureReason? reason, String? comment}) =>
      _repository.close(counted: counted, reason: reason, comment: comment);
}
