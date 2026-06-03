import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/dtos/product_dto.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/data/datasource/product_remote_datasource.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required ProductRemoteDatasource remoteDatasource,
    required ProductLocalDatasource localDatasource,
  }) : _remote = remoteDatasource,
       _local = localDatasource;

  final ProductRemoteDatasource _remote;
  final ProductLocalDatasource _local;

  @override
  Future<Either<Failure, List<Product>>> getAll() async {
    try {
      final products = await _remote.getAll();
      await _local.saveAll(products);
      return Right(products);
    } on DioException catch (e) {
      try {
        final cached = await _local.getAll();
        if (cached.isNotEmpty) return Right(cached);
      } catch (_) {}
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Product>> getById(int id) async {
    try {
      final cached = await _local.getById(id);
      if (cached != null) return Right(cached);
      final product = await _remote.getById(id);
      await _local.save(product);
      return Right(product);
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(ProductDto dto) async {
    try {
      await _remote.create(dto);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(ProductDto dto) async {
    try {
      await _remote.update(dto);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(int id) async {
    try {
      await _remote.delete(id);
      await _local.delete(id);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }
}
