import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/sale/domain/repository/sale_repository.dart';

class CreateSale {
  const CreateSale(this._repository);

  final SaleRepository _repository;

  Future<Either<Failure, Unit>> call(Sale sale) => _repository.create(sale);
}
