import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/recipient/domain/repository/recipient_repository.dart';

class CreateRecipient {
  const CreateRecipient(this._repository);

  final RecipientRepository _repository;

  Future<Either<Failure, Unit>> call(String name) => _repository.create(name);
}
