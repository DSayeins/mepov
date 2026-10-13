import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/transfer/domain/repository/transfer_repository.dart';

/// Boutiques vers lesquelles un transfert peut être envoyé.
class GetTransferDestinations {
  const GetTransferDestinations(this._repository);

  final TransferRepository _repository;

  Future<Either<Failure, List<Shop>>> call() => _repository.getDestinations();
}
