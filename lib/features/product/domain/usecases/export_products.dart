import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class ExportProducts {
  const ExportProducts(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, String?>> call(List<Product> products) =>
      _repository.export(products);
}
