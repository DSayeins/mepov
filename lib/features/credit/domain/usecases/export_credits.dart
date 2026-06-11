import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/credit/domain/repository/credit_repository.dart';

class ExportCredits {
  const ExportCredits(this._repository);

  final CreditRepository _repository;

  Future<Either<Failure, String>> call(Client client) =>
      _repository.exportCredits(client);
}
