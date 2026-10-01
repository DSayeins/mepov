import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';

class DeletePromotion {
  const DeletePromotion(this._repository);
  final PromotionRepository _repository;
  Future<Either<Failure, Unit>> call(String id) => _repository.delete(id);
}
