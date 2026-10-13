import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/transfer.dart';

abstract class TransferRepository {
  Future<Either<Failure, List<Transfer>>> getPending(String shop);

  Future<Either<Failure, bool>> send({
    required Shop toShop,
    required String productName,
    required int quantity,
  });

  Future<Either<Failure, List<Transfer>>> getHistory();

  /// Boutiques de destination : liste du serveur, ou cache si le serveur est injoignable.
  Future<Either<Failure, List<Shop>>> getDestinations();
}
