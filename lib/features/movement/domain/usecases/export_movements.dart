import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/features/movement/domain/repository/movement_repository.dart';

class ExportMovements {
  const ExportMovements(this._repository);

  final MovementRepository _repository;

  Future<Either<Failure, String>> call(String productName, List<Movement> movements) =>
      _repository.export(productName, movements);
}
