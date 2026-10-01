import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/recipient/domain/repository/recipient_repository.dart';

class DeleteRecipient {
  const DeleteRecipient(this._repository);

  final RecipientRepository _repository;

  Future<Either<Failure, Unit>> call(int id) => _repository.delete(id);
}
