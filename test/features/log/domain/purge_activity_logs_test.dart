import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/features/log/domain/repository/activity_log_repository.dart';
import 'package:mepov/features/log/domain/usecases/purge_activity_logs.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements ActivityLogRepository {}

void main() {
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
    when(() => repository.purgeOlderThan(any())).thenAnswer((_) async => const Right(3));
  });

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  test('garde 12 mois : la limite est le même jour, un an plus tôt, à minuit', () async {
    final result = await PurgeActivityLogs(repository)(now: DateTime(2026, 10, 12, 15, 30));

    verify(() => repository.purgeOlderThan(DateTime(2025, 10, 12))).called(1);
    expect(result, const Right<dynamic, int>(3));
  });
}
