import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/print_ticket_z.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetCashier extends Mock implements GetCashier {}

class _MockExportCashier extends Mock implements ExportCashier {}

class _MockPrintTicketZ extends Mock implements PrintTicketZ {}

void main() {
  late _MockGetCashier getCashier;
  late _MockExportCashier exportCashier;
  late _MockPrintTicketZ printTicketZ;

  final closure = CashierClosure(
    id: 'z1',
    number: 1,
    shopId: 's1',
    shopName: 'Boutique',
    periodStart: DateTime(2026, 10, 31, 8),
    periodEnd: DateTime(2026, 10, 31, 20),
    paymentsByMethod: const {},
    expense: 0,
    refund: 0,
    cashExpense: 0,
    cashRefund: 0,
    salesCount: 0,
    expensesCount: 0,
    expected: 0,
    counted: 0,
    gap: 0,
    userId: '1',
    userName: 'Awa',
    createdAt: DateTime(2026, 10, 31, 20),
  );

  setUpAll(() => registerFallbackValue(closure));

  setUp(() {
    getCashier = _MockGetCashier();
    exportCashier = _MockExportCashier();
    printTicketZ = _MockPrintTicketZ();
  });

  CashierBloc buildBloc() =>
      CashierBloc(getCashier: getCashier, exportCashier: exportCashier, printTicketZ: printTicketZ);

  final entries = [CashierEntry(id: '2026-10-01', createdAt: DateTime(2026, 10))];
  final history = CashierHistory(legacyDays: entries);
  final from = DateTime(2026, 10);
  final to = DateTime(2026, 11);

  blocTest<CashierBloc, CashierState>(
    'charge la période demandée',
    build: buildBloc,
    setUp: () => when(() => getCashier(from: from, to: to)).thenAnswer((_) async => Right(history)),
    act: (bloc) => bloc.add(LoadCashierRequested(from: from, to: to)),
    expect: () => [CashierLoading(), CashierLoaded(history)],
  );

  blocTest<CashierBloc, CashierState>(
    'échec de chargement → CashierFailure',
    build: buildBloc,
    setUp: () => when(
      () => getCashier(from: any(named: 'from'), to: any(named: 'to')),
    ).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const LoadCashierRequested()),
    expect: () => [CashierLoading(), CashierFailure(const DatabaseFailure().message)],
  );

  blocTest<CashierBloc, CashierState>(
    'échec d\'export → la liste est conservée pour pouvoir réessayer',
    build: buildBloc,
    setUp: () => when(() => exportCashier(any())).thenAnswer((_) async => const Left(UnknownFailure(message: 'ko'))),
    act: (bloc) => bloc.add(ExportCashierRequested(entries)),
    expect: () => [CashierExporting(entries), CashierExportFailure(entries, 'ko')],
  );

  blocTest<CashierBloc, CashierState>(
    'réimpression du ticket Z : impression de la clôture, aucun changement d\'état',
    build: buildBloc,
    setUp: () => when(() => printTicketZ(closure)).thenAnswer((_) async => const Right(unit)),
    act: (bloc) => bloc.add(TicketZReprintRequested(closure)),
    expect: () => <CashierState>[],
    verify: (_) => verify(() => printTicketZ(closure)).called(1),
  );

  blocTest<CashierBloc, CashierState>(
    'échec de réimpression → CashierPrintFailure, puis retour à la liste chargée',
    build: buildBloc,
    setUp: () {
      when(() => getCashier(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) async => Right(history));
      when(() => printTicketZ(any())).thenAnswer((_) async => const Left(UnknownFailure(message: 'ko')));
    },
    act: (bloc) async {
      bloc.add(const LoadCashierRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(TicketZReprintRequested(closure));
    },
    expect: () => [CashierLoading(), CashierLoaded(history), CashierPrintFailure(entries, 'ko'), CashierLoaded(history)],
  );
}
