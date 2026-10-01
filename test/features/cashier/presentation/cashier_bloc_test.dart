import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetCashier extends Mock implements GetCashier {}

class _MockExportCashier extends Mock implements ExportCashier {}

void main() {
  late _MockGetCashier getCashier;
  late _MockExportCashier exportCashier;

  setUp(() {
    getCashier = _MockGetCashier();
    exportCashier = _MockExportCashier();
  });

  CashierBloc buildBloc() => CashierBloc(getCashier: getCashier, exportCashier: exportCashier);

  final entries = [CashierEntry(id: '2026-10-01', createdAt: DateTime(2026, 10))];
  final from = DateTime(2026, 10);
  final to = DateTime(2026, 11);

  blocTest<CashierBloc, CashierState>(
    'charge la période demandée',
    build: buildBloc,
    setUp: () => when(() => getCashier(from: from, to: to)).thenAnswer((_) async => Right(entries)),
    act: (bloc) => bloc.add(LoadCashierRequested(from: from, to: to)),
    expect: () => [CashierLoading(), CashierLoaded(entries)],
  );

  blocTest<CashierBloc, CashierState>(
    'échec de chargement → CashierFailure',
    build: buildBloc,
    setUp: () => when(() => getCashier(from: any(named: 'from'), to: any(named: 'to')))
        .thenAnswer((_) async => const Left(DatabaseFailure())),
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
}
