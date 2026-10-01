import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/features/transfer/domain/repository/transfer_repository.dart';

class GetPendingTransfers {
  const GetPendingTransfers(this._repository);

  final TransferRepository _repository;

  Future<Either<Failure, List<Transfer>>> call(String shop) =>
      _repository.getPending(shop);
}
