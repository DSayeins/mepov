import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/data/repository/activity_log_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ActivityLogLocalDatasource {}

void main() {
  late _MockDatasource datasource;
  late ActivityLogRepositoryImpl repository;

  setUp(() {
    datasource = _MockDatasource();
    repository = ActivityLogRepositoryImpl(datasource);
  });

  test('renvoie les entrées du datasource', () async {
    when(() => datasource.getAll(limit: any(named: 'limit'))).thenAnswer((_) async => []);
    expect((await repository.getAll()).isRight(), isTrue);
  });

  test('erreur de lecture → DatabaseFailure avec le message du journal', () async {
    when(() => datasource.getAll(limit: any(named: 'limit'))).thenThrow(StateError('disk'));
    final failure = (await repository.getAll()).fold((f) => f, (_) => null);
    expect(failure, isA<DatabaseFailure>());
    expect(failure!.message, AppTexts.logLoadError);
  });
}
