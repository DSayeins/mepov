import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_local_datasource.dart';
import 'package:mepov/features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements DashboardLocalDatasource {}

void main() {
  test('erreur de lecture → DatabaseFailure', () async {
    final datasource = _MockDatasource();
    when(() => datasource.get(now: any(named: 'now'))).thenThrow(StateError('disk'));

    final result = await DashboardRepositoryImpl(localDatasource: datasource).getDashboard();
    expect(result.fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });
}
