import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class GetProductStats {
  const GetProductStats(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, ProductStats>> call({
    DateTime? from,
    DateTime? to,
    ProductSalesSort sort = ProductSalesSort.quantity,
  }) => _repository.getStats(from: from, to: to, sort: sort);
}
