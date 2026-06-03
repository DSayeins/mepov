import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class GetAllProducts {
  const GetAllProducts(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, List<Product>>> call() => _repository.getAll();
}
