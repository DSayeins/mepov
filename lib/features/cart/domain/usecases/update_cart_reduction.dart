import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';

class UpdateCartReduction {
  const UpdateCartReduction(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, Unit>> call(String productId, int reduction) =>
      _repository.updateReduction(productId, reduction);
}
