import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ActivityLogLocalDatasource {}

void main() {
  late _MockDatasource datasource;
  late ActivityLogService service;

  setUpAll(() => registerFallbackValue(ActivityLog(id: 'x', action: ActivityAction.login, createdAt: DateTime(2026))));

  setUp(() {
    datasource = _MockDatasource();
    service = ActivityLogService(datasource, UserService()..set('Awa', UserRole.admin));
  });

  test('enregistre l\'action avec l\'utilisateur connecté', () async {
    when(() => datasource.insert(any())).thenAnswer((_) async {});

    await service.log(ActivityAction.saleCreated, details: '5 000');

    final log = verify(() => datasource.insert(captureAny())).captured.single as ActivityLog;
    expect(log.action, ActivityAction.saleCreated);
    expect(log.username, 'Awa');
    expect(log.details, '5 000');
  });

  test('une erreur d\'écriture ne remonte pas à l\'appelant', () async {
    when(() => datasource.insert(any())).thenThrow(StateError('disk'));
    await expectLater(service.log(ActivityAction.login), completes);
  });
}
