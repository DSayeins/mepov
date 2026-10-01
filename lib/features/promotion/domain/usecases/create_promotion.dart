import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';

class CreatePromotion {
  const CreatePromotion(this._repository);
  final PromotionRepository _repository;
  Future<Either<Failure, Unit>> call({
    required List<String> productIds,
    required List<String> productNames,
    required DiscountType type,
    required int value,
    required DateTime startDate,
    required DateTime endDate,
  }) => _repository.create(
    productIds:   productIds,
    productNames: productNames,
    type:         type,
    value:        value,
    startDate:    startDate,
    endDate:      endDate,
  );
}
