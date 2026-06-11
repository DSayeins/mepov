import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/credit/domain/repository/credit_repository.dart';

class GetCredits {
  const GetCredits(this._repository);

  final CreditRepository _repository;

  Future<Either<Failure, List<Client>>> call() => _repository.getCredits();
}
