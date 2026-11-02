import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/sale/domain/repository/sale_repository.dart';

class GetSalesByShop {
  const GetSalesByShop(this._repository);

  final SaleRepository _repository;

  Future<Either<Failure, List<Sale>>> call({DateTime? from, DateTime? to}) =>
      _repository.getSales(from: from, to: to);
}
