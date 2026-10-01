import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';

class GetActivePromotionForProduct {
  const GetActivePromotionForProduct(this._repository);
  final PromotionRepository _repository;
  Future<Either<Failure, Promotion?>> call(String productId) =>
      _repository.getActiveForProduct(productId);
}
