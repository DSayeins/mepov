import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class GetBestSellers {
  const GetBestSellers(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, List<Map<String, dynamic>>>> call({int limit = 5}) =>
      _repository.getBestSellers(limit: limit);
}
