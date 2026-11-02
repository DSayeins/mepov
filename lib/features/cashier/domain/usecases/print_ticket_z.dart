import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/features/cashier/domain/repository/closure_repository.dart';

class PrintTicketZ {
  PrintTicketZ(this._repository);

  final ClosureRepository _repository;

  Future<Either<Failure, Unit>> call(CashierClosure closure) => _repository.printTicketZ(closure);
}
