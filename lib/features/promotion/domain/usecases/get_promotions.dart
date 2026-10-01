import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';

class GetPromotions {
  const GetPromotions(this._repository);
  final PromotionRepository _repository;
  Future<Either<Failure, List<Promotion>>> call() => _repository.getAll();
}
