import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/promotion/data/datasource/promotion_local_datasource.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';

class PromotionRepositoryImpl implements PromotionRepository {
  const PromotionRepositoryImpl(this._datasource);

  final PromotionLocalDatasource _datasource;

  @override
  Future<Either<Failure, List<Promotion>>> getAll() async {
    try {
      return Right(await _datasource.getAll());
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Promotion?>> getActiveForProduct(String productId) async {
    try {
      return Right(await _datasource.getActiveForProduct(productId));
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create({
    required List<String> productIds,
    required List<String> productNames,
    required DiscountType type,
    required int value,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      await _datasource.insert(
        productIds:   productIds,
        productNames: productNames,
        type:         type == DiscountType.percentage ? 'percentage' : 'fixed',
        value:        value,
        startDate:    startDate,
        endDate:      endDate,
      );
      return const Right(unit);
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      await _datasource.delete(id);
      return const Right(unit);
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }
}
