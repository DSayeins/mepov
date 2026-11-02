import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';

abstract class ClosureRepository {
  Future<Either<Failure, CurrentRegister>> getCurrentRegister();

  Future<Either<Failure, CashierClosure>> close({required int counted, ClosureReason? reason, String? comment});

  Future<Either<Failure, bool>> hasPending();

  Future<Either<Failure, List<CashierClosure>>> getClosures({DateTime? from, DateTime? to});

  Future<Either<Failure, Unit>> printTicketZ(CashierClosure closure);
}
