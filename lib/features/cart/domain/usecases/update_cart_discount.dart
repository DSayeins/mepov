import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';

class UpdateCartDiscount {
  const UpdateCartDiscount(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, Unit>> call(int discount) => _repository.updateDiscount(discount);
}
