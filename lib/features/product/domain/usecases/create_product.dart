import 'package:dartz/dartz.dart';
import 'package:mepov/cores/dtos/product_dto.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class CreateProduct {
  const CreateProduct(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, Unit>> call(ProductDto dto) => _repository.create(dto);
}
