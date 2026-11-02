import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mepov/features/cashier/domain/repository/closure_repository.dart';

class GetCurrentRegister {
  GetCurrentRegister(this._repository);

  final ClosureRepository _repository;

  Future<Either<Failure, CurrentRegister>> call() => _repository.getCurrentRegister();
}
