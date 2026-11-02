import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cashier/domain/repository/closure_repository.dart';

class GetPendingClosure {
  GetPendingClosure(this._repository);

  final ClosureRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.hasPending();
}
