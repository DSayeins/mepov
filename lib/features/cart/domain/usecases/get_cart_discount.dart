import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';

class GetCartDiscount {
  const GetCartDiscount(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, int>> call() => _repository.getDiscount();
}
