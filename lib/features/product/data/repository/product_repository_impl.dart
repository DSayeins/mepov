import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/data/service/product_export_service.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';
import 'package:uuid/uuid.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({required ProductLocalDatasource localDatasource, required ProductExportService exportService})
    : _local = localDatasource,
      _export = exportService;

  final ProductLocalDatasource _local;
  final ProductExportService _export;

  @override
  Future<Either<Failure, List<Product>>> getAll() async {
    try {
      return Right(await _local.getAll());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Product>> getById(String id) async {
    try {
      final product = await _local.getById(id);
      if (product != null) return Right(product);
      return const Left(NotFoundFailure());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(Product product) async {
    try {
      final duplicate = await _local.findSimilar(name: product.name, barcode: product.barcode);
      if (duplicate != null) return const Left(ValidationFailure());

      final id = const Uuid().v4();
      await _local.create(product.copyWith(id: id, createdAt: DateTime.now()));
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(Product product) async {
    try {
      final duplicate = await _local.findSimilar(name: product.name, barcode: product.barcode, excludeId: product.id);
      if (duplicate != null) return const Left(ValidationFailure());

      await _local.update(product);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      if (await _local.hasMovements(id)) {
        return Left(ValidationFailure(message: AppTexts.productDeleteBlockedByMovements));
      }
      await _local.delete(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String?>> export(List<Product> products) async {
    try {
      final path = await _export.exportToExcel(products);
      return Right(path);
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getLowMovementProducts({int days = 30, int maxMovements = 3}) async {
    try {
      return Right(await _local.getLowMovementProducts(days: days, maxMovements: maxMovements));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getBestSellers({int limit = 5}) async {
    try {
      return Right(await _local.getSalesByProduct(ascending: false, limit: limit));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getWorstSellers({int limit = 5}) async {
    try {
      return Right(await _local.getSalesByProduct(ascending: true, limit: limit));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
