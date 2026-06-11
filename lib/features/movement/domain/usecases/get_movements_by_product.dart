import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/features/movement/domain/repository/movement_repository.dart';

class GetMovementsByProduct {
  const GetMovementsByProduct(this._repository);

  final MovementRepository _repository;

  Future<Either<Failure, List<Movement>>> call(String productId) => _repository.getByProduct(productId);
}
