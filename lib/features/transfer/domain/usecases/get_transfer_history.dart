import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/features/transfer/domain/repository/transfer_repository.dart';

class GetTransferHistory {
  const GetTransferHistory(this._repository);

  final TransferRepository _repository;

  Future<Either<Failure, List<Transfer>>> call() =>
      _repository.getHistory();
}
