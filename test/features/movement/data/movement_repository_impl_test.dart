import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/error/stock_exception.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/movement/data/datasource/movement_local_datasource.dart';
import 'package:mepov/features/movement/data/repository/movement_repository_impl.dart';
import 'package:mepov/features/movement/data/service/movement_export_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements MovementLocalDatasource {}

class _MockExport extends Mock implements MovementExportService {}

void main() {
  late _MockDatasource datasource;
  late MovementRepositoryImpl repository;

  final movement = Movement(
    id: 'm1',
    productId: 'p1',
    type: MovementType.stockIn,
    quantity: 5,
    createdAt: DateTime(2026, 10, 13),
  );

  setUpAll(() => registerFallbackValue(movement));

  setUp(() {
    datasource = _MockDatasource();
    repository = MovementRepositoryImpl(localDatasource: datasource, exportService: _MockExport());
    when(() => datasource.getActiveShop()).thenAnswer((_) async => null);
  });

  Failure? failureOf(Either<Failure, Object?> result) => result.fold((f) => f, (_) => null);

  test('erreur de lecture → DatabaseFailure', () async {
    when(() => datasource.getByProduct(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getByProduct('p1')), isA<DatabaseFailure>());
  });

  test('erreur de création → DatabaseFailure', () async {
    when(() => datasource.create(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.create(movement)), isA<DatabaseFailure>());
  });

  test('erreur de modification → DatabaseFailure', () async {
    when(() => datasource.update(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.update(movement)), isA<DatabaseFailure>());
  });

  test('stock insuffisant → ValidationFailure avec le stock disponible', () async {
    when(() => datasource.create(any())).thenThrow(const InsufficientStockException(3));
    final failure = failureOf(await repository.create(movement));
    expect(failure, isA<ValidationFailure>());
    expect(failure!.message, AppTexts.movementInsufficientStock(3));
  });

  group('complément avec la boutique active', () {
    setUp(() {
      when(() => datasource.getActiveShop()).thenAnswer((_) async => const Shop(id: 's1', name: 'Plateau'));
      when(() => datasource.create(any())).thenAnswer((_) async {});
    });

    Future<Movement> created(Movement m) async {
      await repository.create(m);
      return verify(() => datasource.create(captureAny())).captured.single as Movement;
    }

    test('ajustement : l\'origine et la destination saisies sont conservées', () async {
      final m = await created(
        movement.copyWith(type: MovementType.adjustment, origin: 'Réserve', destination: 'Rayon'),
      );
      expect((m.origin, m.destination), ('Réserve', 'Rayon'));
    });

    test('ajustement sans origine ni destination : la boutique les complète', () async {
      final m = await created(movement.copyWith(type: MovementType.adjustment));
      expect((m.origin, m.destination), ('Plateau', 'Plateau'));
    });

    test('entrée : la boutique devient la destination', () async {
      final m = await created(movement.copyWith(origin: 'Fournisseur A'));
      expect((m.origin, m.destination), ('Fournisseur A', 'Plateau'));
    });
  });

  test('boutique active illisible → DatabaseFailure', () async {
    when(() => datasource.getActiveShop()).thenThrow(StateError('disk'));
    expect(failureOf(await repository.create(movement)), isA<DatabaseFailure>());
  });
}
