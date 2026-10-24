import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/movement/domain/usecases/create_movement.dart';
import 'package:mepov/features/movement/domain/usecases/export_movements.dart';
import 'package:mepov/features/movement/domain/usecases/get_movements_by_product.dart';
import 'package:mepov/features/movement/domain/usecases/update_movement.dart';
import 'package:mepov/features/movement/presentation/bloc/movement_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetMovements extends Mock implements GetMovementsByProduct {}

class _MockCreateMovement extends Mock implements CreateMovement {}

class _MockUpdateMovement extends Mock implements UpdateMovement {}

class _MockExportMovements extends Mock implements ExportMovements {}

class _MockLog extends Mock implements ActivityLogService {}

void main() {
  late _MockGetMovements getMovements;
  late _MockCreateMovement createMovement;
  late _MockUpdateMovement updateMovement;
  late _MockExportMovements exportMovements;
  late _MockLog log;

  final entry = Movement(
    id: 'm1',
    productId: 'p1',
    type: MovementType.stockIn,
    quantity: 7,
    reason: 'Réassort',
    createdAt: DateTime(2026, 10, 13, 9),
  );

  setUpAll(() {
    registerFallbackValue(entry);
    registerFallbackValue(ActivityAction.login);
  });

  setUp(() {
    getMovements = _MockGetMovements();
    createMovement = _MockCreateMovement();
    updateMovement = _MockUpdateMovement();
    exportMovements = _MockExportMovements();
    log = _MockLog();
    when(() => log.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
  });

  MovementBloc build() => MovementBloc(
    getMovementsByProduct: getMovements,
    createMovement: createMovement,
    updateMovement: updateMovement,
    exportMovements: exportMovements,
    activityLogService: log,
  );

  group('chargement', () {
    blocTest<MovementBloc, MovementState>(
      'charge les mouvements du produit',
      build: build,
      act: (bloc) => bloc.add(const LoadMovementsRequested('p1')),
      expect: () => [MovementLoading(), MovementLoaded([entry])],
      verify: (_) => verify(() => getMovements('p1')).called(1),
    );

    blocTest<MovementBloc, MovementState>(
      'échec : message de l\'échec',
      build: build,
      setUp: () => when(() => getMovements(any())).thenAnswer((_) async => const Left(DatabaseFailure(message: 'ko'))),
      act: (bloc) => bloc.add(const LoadMovementsRequested('p1')),
      expect: () => [MovementLoading(), const MovementFailure('ko')],
    );
  });

  group('création', () {
    blocTest<MovementBloc, MovementState>(
      'réussie : journalisée puis liste rechargée',
      build: build,
      setUp: () => when(() => createMovement(any())).thenAnswer((_) async => const Right(unit)),
      act: (bloc) => bloc.add(CreateMovementRequested(entry)),
      expect: () => [MovementProcessing(), MovementLoading(), MovementLoaded([entry])],
      verify: (_) =>
          verify(() => log.log(ActivityAction.movementCreated, details: 'Entrée · 7 · Réassort')).called(1),
    );

    blocTest<MovementBloc, MovementState>(
      'échec : message de l\'échec, rien de journalisé ni rechargé',
      build: build,
      setUp: () => when(() => createMovement(any())).thenAnswer(
        (_) async => const Left(ValidationFailure(message: 'Stock insuffisant')),
      ),
      act: (bloc) => bloc.add(CreateMovementRequested(entry)),
      expect: () => [MovementProcessing(), const MovementFailure('Stock insuffisant')],
      verify: (_) {
        verifyNever(() => log.log(any(), details: any(named: 'details')));
        verifyNever(() => getMovements(any()));
      },
    );
  });

  group('modification', () {
    blocTest<MovementBloc, MovementState>(
      'réussie : journalisée puis liste rechargée',
      build: build,
      setUp: () => when(() => updateMovement(any())).thenAnswer((_) async => const Right(unit)),
      act: (bloc) => bloc.add(UpdateMovementRequested(entry)),
      expect: () => [MovementProcessing(), MovementLoading(), MovementLoaded([entry])],
      verify: (_) => verify(() => log.log(ActivityAction.movementUpdated, details: any(named: 'details'))).called(1),
    );

    blocTest<MovementBloc, MovementState>(
      'échec : message de l\'échec',
      build: build,
      setUp: () => when(() => updateMovement(any())).thenAnswer((_) async => const Left(DatabaseFailure(message: 'ko'))),
      act: (bloc) => bloc.add(UpdateMovementRequested(entry)),
      expect: () => [MovementProcessing(), const MovementFailure('ko')],
    );
  });

  group('export', () {
    blocTest<MovementBloc, MovementState>(
      'réussi : la liste reste disponible pendant et après l\'export',
      build: build,
      setUp: () => when(() => exportMovements(any(), any())).thenAnswer((_) async => const Right('mouvements.xlsx')),
      act: (bloc) => bloc.add(ExportMovementsRequested(productName: 'Riz 5 kg', movements: [entry])),
      expect: () => [MovementExporting([entry]), MovementExported([entry])],
      verify: (_) => verify(() => exportMovements('Riz 5 kg', [entry])).called(1),
    );

    blocTest<MovementBloc, MovementState>(
      'échec : message de l\'échec',
      build: build,
      setUp: () => when(() => exportMovements(any(), any())).thenAnswer((_) async => const Left(UnknownFailure(message: 'ko'))),
      act: (bloc) => bloc.add(ExportMovementsRequested(productName: 'Riz 5 kg', movements: [entry])),
      expect: () => [MovementExporting([entry]), const MovementFailure('ko')],
    );
  });
}
