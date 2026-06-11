import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';

class GetCartItems {
  const GetCartItems(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, List<SaleItem>>> call() => _repository.getItems();
}
