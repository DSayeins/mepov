import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/error/stock_exception.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/features/movement/data/datasource/movement_local_datasource.dart';
import 'package:mepov/features/movement/data/service/movement_export_service.dart';
import 'package:mepov/features/movement/domain/repository/movement_repository.dart';

class MovementRepositoryImpl implements MovementRepository {
  MovementRepositoryImpl({
    required MovementLocalDatasource localDatasource,
    required MovementExportService exportService,
  })  : _local = localDatasource,
        _exportService = exportService;

  final MovementLocalDatasource _local;
  final MovementExportService _exportService;

  @override
  Future<Either<Failure, List<Movement>>> getByProduct(String productId) async {
    try {
      return Right(await _local.getByProduct(productId));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(Movement movement) async {
    try {
      final shop = await _local.getActiveShop();
      await _local.create(_enrich(movement, shop: shop?.name));
      return const Right(unit);
    } on InsufficientStockException catch (e) {
      return Left(ValidationFailure(message: AppTexts.movementInsufficientStock(e.available)));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String>> export(String productName, List<Movement> movements) async {
    try {
      final path = await _exportService.exportToExcel(productName, movements);
      return Right(path);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> update(Movement movement) async {
    try {
      final shop = await _local.getActiveShop();
      await _local.update(_enrich(movement, shop: shop?.name));
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  /// Complète avec la boutique active les champs laissés vides ; ne remplace jamais une saisie.
  Movement _enrich(Movement movement, {String? shop}) {
    if (shop == null) return movement;
    return switch (movement.type) {
      MovementType.stockIn => movement.copyWith(destination: movement.destination ?? shop),
      MovementType.stockOut => movement.copyWith(origin: movement.origin ?? shop),
      MovementType.adjustment => movement.copyWith(
        origin: movement.origin ?? shop,
        destination: movement.destination ?? shop,
      ),
    };
  }
}
