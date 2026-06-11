import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/sale/domain/repository/sale_repository.dart';

class GetSaleItems {
  const GetSaleItems(this._repository);

  final SaleRepository _repository;

  Future<Either<Failure, List<SaleItem>>> call(String saleId) => _repository.getItems(saleId);
}
