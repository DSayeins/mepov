import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/data/repository/product_repository_impl.dart';
import 'package:mepov/features/product/data/service/product_export_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ProductLocalDatasource {}

class _MockExport extends Mock implements ProductExportService {}

void main() {
  late _MockDatasource datasource;
  late ProductRepositoryImpl repository;

  final rice = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 10, createdAt: DateTime(2026, 10));

  setUpAll(() => registerFallbackValue(rice));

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

  test('erreur des produits peu mouvementés → DatabaseFailure', () async {
    when(
      () => datasource.getLowMovementProducts(
        days: any(named: 'days'),
        maxMovements: any(named: 'maxMovements'),
      ),
    ).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getLowMovementProducts()), isA<DatabaseFailure>());
  });

  test('erreur des meilleures et pires ventes → DatabaseFailure', () async {
    when(
      () => datasource.getSalesByProduct(
        ascending: any(named: 'ascending'),
        limit: any(named: 'limit'),
      ),
    ).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getBestSellers()), isA<DatabaseFailure>());
    expect(failureOf(await repository.getWorstSellers()), isA<DatabaseFailure>());
  });
}
