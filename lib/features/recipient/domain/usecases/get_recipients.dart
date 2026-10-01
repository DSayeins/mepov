import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/recipient/domain/models/recipient.dart';
import 'package:mepov/features/recipient/domain/repository/recipient_repository.dart';

class GetRecipients {
  const GetRecipients(this._repository);

  final RecipientRepository _repository;

  Future<Either<Failure, List<Recipient>>> call() => _repository.getAll();
}
