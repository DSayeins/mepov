import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';

abstract class PromotionRepository {
  Future<Either<Failure, List<Promotion>>> getAll();
  Future<Either<Failure, Promotion?>> getActiveForProduct(String productId);
  Future<Either<Failure, Unit>> create({
    required List<String> productIds,
    required List<String> productNames,
    required DiscountType type,
    required int value,
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<Either<Failure, Unit>> delete(String id);
}
