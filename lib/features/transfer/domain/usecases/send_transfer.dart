import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/transfer/domain/repository/transfer_repository.dart';

class SendTransfer {
  const SendTransfer(this._repository);

  final TransferRepository _repository;

  Future<Either<Failure, bool>> call({
    required Shop toShop,
    required String productName,
    required int quantity,
  }) => _repository.send(
    toShop: toShop,
    productName: productName,
    quantity: quantity,
  );
}
