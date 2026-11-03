import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/data/repository/product_repository_impl.dart';
import 'package:mepov/features/product/data/service/product_export_service.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ProductLocalDatasource {}

class _MockExport extends Mock implements ProductExportService {}

void main() {
  late _MockDatasource datasource;
  late ProductRepositoryImpl repository;

  final rice = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 10, createdAt: DateTime(2026, 10));

  setUpAll(() {
    registerFallbackValue(rice);
    registerFallbackValue(ProductSalesSort.quantity);
  });

  setUp(() {
    datasource = _MockDatasource();
    repository = ProductRepositoryImpl(localDatasource: datasource, exportService: _MockExport());
    when(
      () => datasource.findSimilar(
        name: any(named: 'name'),
        barcode: any(named: 'barcode'),
        excludeId: any(named: 'excludeId'),
      ),
    ).thenAnswer((_) async => null);
    when(() => datasource.hasMovements(any())).thenAnswer((_) async => false);
  });

  Failure? failureOf(Either<Failure, Object?> result) => result.fold((f) => f, (_) => null);

  test('erreur de lecture → DatabaseFailure', () async {
    when(() => datasource.getAll()).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getAll()), isA<DatabaseFailure>());
  });

  test('erreur de lecture d\'un produit → DatabaseFailure', () async {
    when(() => datasource.getById(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getById('p1')), isA<DatabaseFailure>());
  });

  test('produit introuvable → NotFoundFailure (inchangé)', () async {
    when(() => datasource.getById(any())).thenAnswer((_) async => null);
    expect(failureOf(await repository.getById('p1')), isA<NotFoundFailure>());
  });

  test('erreur de création → DatabaseFailure', () async {
    when(() => datasource.create(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.create(rice)), isA<DatabaseFailure>());
  });

  test('erreur de modification → DatabaseFailure', () async {
    when(() => datasource.update(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.update(rice)), isA<DatabaseFailure>());
  });

  test('erreur de suppression → DatabaseFailure', () async {
    when(() => datasource.delete(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.delete('p1')), isA<DatabaseFailure>());
  });

  test('erreur pendant la recherche de doublon → DatabaseFailure', () async {
    when(
      () => datasource.findSimilar(
        name: any(named: 'name'),
        barcode: any(named: 'barcode'),
        excludeId: any(named: 'excludeId'),
      ),
    ).thenThrow(StateError('disk'));
    expect(failureOf(await repository.create(rice)), isA<DatabaseFailure>());
  });

  test('erreur des statistiques → DatabaseFailure', () async {
    when(
      () => datasource.getSalesByProduct(
        from: any(named: 'from'),
        to: any(named: 'to'),
        sort: any(named: 'sort'),
        ascending: any(named: 'ascending'),
        limit: any(named: 'limit'),
      ),
    ).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getStats()), isA<DatabaseFailure>());
  });

  test('statistiques : plus et moins vendus de la période, articles peu mouvementés', () async {
    final from = DateTime(2026, 10);
    final to = DateTime(2026, 11);
    const best = [ProductSalesStat(productId: 'p1', productName: 'Riz 5 kg', quantitySold: 8)];
    const worst = [ProductSalesStat(productId: 'p2', productName: 'Sel', quantitySold: 1)];
    const sort = ProductSalesSort.revenue;
    when(() => datasource.getSalesByProduct(from: from, to: to, sort: sort)).thenAnswer((_) async => best);
    when(
      () => datasource.getSalesByProduct(from: from, to: to, sort: sort, ascending: true),
    ).thenAnswer((_) async => worst);
    when(() => datasource.getLowMovementProducts()).thenAnswer((_) async => [rice]);

    final stats = (await repository.getStats(from: from, to: to, sort: sort)).fold((_) => null, (s) => s);
    expect(stats, ProductStats(bestSellers: best, worstSellers: worst, lowMovement: [rice]));
  });
}
