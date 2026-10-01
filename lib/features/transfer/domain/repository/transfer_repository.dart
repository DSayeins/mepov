import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/transfer.dart';

abstract class TransferRepository {
  Future<Either<Failure, List<Transfer>>> getPending(String shop);

  Future<Either<Failure, bool>> send({
    required String fromShop,
    required String toShop,
    required String productName,
    required int quantity,
  });

  Future<Either<Failure, List<Transfer>>> getHistory();
}
