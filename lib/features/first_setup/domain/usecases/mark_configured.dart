import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/first_setup/domain/repository/first_setup_repository.dart';

class MarkConfigured {
  const MarkConfigured(this._repository);
  final FirstSetupRepository _repository;
  Future<Either<Failure, void>> call() => _repository.markConfigured();
}
