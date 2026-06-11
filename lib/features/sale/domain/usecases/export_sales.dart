import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/sale/domain/repository/sale_repository.dart';

class ExportSales {
  const ExportSales(this._repository);

  final SaleRepository _repository;

  Future<Either<Failure, String>> call(List<Sale> sales) =>
      _repository.export(sales);
}
