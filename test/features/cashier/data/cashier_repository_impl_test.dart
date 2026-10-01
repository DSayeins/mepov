import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/repository/cashier_repository_impl.dart';
import 'package:mepov/features/cashier/data/service/cashier_export_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements CashierLocalDatasource {}

class _MockExport extends Mock implements CashierExportService {}

void main() {
  late _MockDatasource datasource;
  late _MockExport exportService;
  late CashierRepositoryImpl repository;

  setUp(() {
    datasource = _MockDatasource();
    exportService = _MockExport();
    repository = CashierRepositoryImpl(localDatasource: datasource, exportService: exportService);
  });

  test('transmet la période au datasource', () async {
    final from = DateTime(2026, 10);
    final to = DateTime(2026, 11);
    when(() => datasource.getAll(from: from, to: to)).thenAnswer((_) async => []);

    await repository.getAll(from: from, to: to);

    verify(() => datasource.getAll(from: from, to: to)).called(1);
  });

  test('erreur de lecture → DatabaseFailure', () async {
    when(() => datasource.getAll(from: any(named: 'from'), to: any(named: 'to'))).thenThrow(StateError('disk'));
    expect((await repository.getAll()).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });

  test('erreur d\'export → message d\'export dédié', () async {
    when(() => exportService.exportToExcel(any())).thenThrow(StateError('fichier verrouillé'));
    final failure = (await repository.export(const [])).fold((f) => f, (_) => null);
    expect(failure!.message, AppTexts.cashierExportError);
  });
}
