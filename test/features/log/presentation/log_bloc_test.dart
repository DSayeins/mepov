import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/domain/usecases/get_activity_logs.dart';
import 'package:mepov/features/log/presentation/bloc/log_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetActivityLogs extends Mock implements GetActivityLogs {}

void main() {
  late _MockGetActivityLogs getActivityLogs;

  setUp(() => getActivityLogs = _MockGetActivityLogs());

  LogBloc buildBloc() => LogBloc(getActivityLogs: getActivityLogs);

  final logs = [
    ActivityLog(id: 'l1', action: ActivityAction.login, createdAt: DateTime(2026, 10, 12, 9), username: 'Admin'),
  ];

  blocTest<LogBloc, LogState>(
    'charge le journal',
    build: buildBloc,
    setUp: () => when(() => getActivityLogs(limit: any(named: 'limit'))).thenAnswer((_) async => Right(logs)),
    act: (bloc) => bloc.add(const LoadLogsRequested()),
    expect: () => [const LogLoading(), LogLoaded(logs)],
  );

  blocTest<LogBloc, LogState>(
    'échec de chargement → LogFailure avec le message de l\'échec',
    build: buildBloc,
    setUp: () => when(() => getActivityLogs(limit: any(named: 'limit')))
        .thenAnswer((_) async => const Left(DatabaseFailure(message: 'ko'))),
    act: (bloc) => bloc.add(const LoadLogsRequested()),
    expect: () => [const LogLoading(), const LogFailure('ko')],
  );
}
