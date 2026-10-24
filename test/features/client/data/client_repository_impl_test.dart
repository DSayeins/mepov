import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/client/data/datasource/client_local_datasource.dart';
import 'package:mepov/features/client/data/repository/client_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ClientLocalDatasource {}

void main() {
  late _MockDatasource datasource;
  late ClientRepositoryImpl repository;

  final awa = Client(id: 'c1', name: 'Awa', createdAt: DateTime(2026, 10));

  setUpAll(() => registerFallbackValue(awa));

  setUp(() {
    datasource = _MockDatasource();
    repository = ClientRepositoryImpl(localDatasource: datasource);
    when(() => datasource.hasCredits(any())).thenAnswer((_) async => false);
  });

  Failure? failureOf(Either<Failure, Object?> result) => result.fold((f) => f, (_) => null);

  test('erreur de lecture → DatabaseFailure', () async {
    when(() => datasource.getAll()).thenThrow(StateError('disk'));
    expect(failureOf(await repository.getClients()), isA<DatabaseFailure>());
  });

  test('erreur de création → DatabaseFailure', () async {
    when(() => datasource.create(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.create(awa)), isA<DatabaseFailure>());
  });

  test('erreur de modification → DatabaseFailure', () async {
    when(() => datasource.update(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.update(awa)), isA<DatabaseFailure>());
  });

  test('erreur de suppression → DatabaseFailure', () async {
    when(() => datasource.delete(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.delete('c1')), isA<DatabaseFailure>());
  });

  test('erreur pendant la vérification des crédits → DatabaseFailure', () async {
    when(() => datasource.hasCredits(any())).thenThrow(StateError('disk'));
    expect(failureOf(await repository.delete('c1')), isA<DatabaseFailure>());
  });

  test('client avec crédits → ValidationFailure (inchangé)', () async {
    when(() => datasource.hasCredits(any())).thenAnswer((_) async => true);
    expect(failureOf(await repository.delete('c1')), isA<ValidationFailure>());
    verifyNever(() => datasource.delete(any()));
  });
}
