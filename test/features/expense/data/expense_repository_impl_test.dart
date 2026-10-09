import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/data/datasource/expense_local_datasource.dart';
import 'package:mepov/features/expense/data/repository/expense_repository_impl.dart';
import 'package:mepov/features/expense/data/service/expense_export_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ExpenseLocalDatasource {}

class _MockExport extends Mock implements ExpenseExportService {}

void main() {
  late _MockDatasource datasource;
  late ExpenseRepositoryImpl repository;

  final expense = Expense(id: 'd1', amount: 2000, category: 'Transport', createdAt: DateTime(2026, 10, 1));

  setUpAll(() => registerFallbackValue(expense));

  setUp(() {
    datasource = _MockDatasource();
    repository = ExpenseRepositoryImpl(localDatasource: datasource, exportService: _MockExport());
  });

  Failure? failureOf(Either<Failure, Object?> result) => result.fold((f) => f, (_) => null);

  test('erreur de lecture → DatabaseFailure', () async {
    when(() => datasource.getAll()).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getAll()), isA<DatabaseFailure>());
  });

  test('erreur de création → DatabaseFailure', () async {
    when(() => datasource.create(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.create(expense)), isA<DatabaseFailure>());
  });

  test('erreur de modification → DatabaseFailure', () async {
    when(() => datasource.update(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.update(expense)), isA<DatabaseFailure>());
  });

  test('erreur de suppression → DatabaseFailure', () async {
    when(() => datasource.delete(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.delete('d1')), isA<DatabaseFailure>());
  });
}
