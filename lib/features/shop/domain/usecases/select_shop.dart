import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/shop/domain/repository/shop_repository.dart';

class SelectShop {
  const SelectShop(this._repository);

  final ShopRepository _repository;

  Future<Either<Failure, Unit>> call(Shop shop) => _repository.selectShop(shop);
}
