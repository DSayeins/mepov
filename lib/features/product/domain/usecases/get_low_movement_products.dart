import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class GetLowMovementProducts {
  const GetLowMovementProducts(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, List<Product>>> call({int days = 30, int maxMovements = 3}) =>
      _repository.getLowMovementProducts(days: days, maxMovements: maxMovements);
}
