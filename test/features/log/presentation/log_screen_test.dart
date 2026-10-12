import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/domain/usecases/get_activity_logs.dart';
import 'package:mepov/features/log/presentation/bloc/log_bloc.dart';
import 'package:mepov/features/log/presentation/views/log_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetActivityLogs extends Mock implements GetActivityLogs {}

void main() {
  late _MockGetActivityLogs getActivityLogs;
  late UserService userService;

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    getActivityLogs = _MockGetActivityLogs();
    userService = UserService()..set('Admin', UserRole.admin);
    sl.registerSingleton<UserService>(userService);
    sl.registerFactory<LogBloc>(() => LogBloc(getActivityLogs: getActivityLogs));
    when(() => getActivityLogs(limit: any(named: 'limit'))).thenAnswer(
      (_) async => Right([
        ActivityLog(id: 'l1', action: ActivityAction.login, createdAt: DateTime(2026, 10, 12, 9), username: 'Awa'),
      ]),
    );
  });

  tearDown(() => sl.reset());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: LogScreen())));
    await tester.pumpAndSettle();
  }

  testWidgets('non-admin : accès refusé, rien n\'est chargé', (tester) async {
    userService.set('Caissier', UserRole.cashier);
    await pumpScreen(tester);

    expect(find.text(AppTexts.errorUnauthorized), findsOneWidget);
    verifyNever(() => getActivityLogs(limit: any(named: 'limit')));
  });

  testWidgets('admin : le journal est affiché', (tester) async {
    await pumpScreen(tester);

    expect(find.text(ActivityAction.login.label), findsOneWidget);
    expect(find.text('Awa'), findsOneWidget);
    expect(find.text('12/10/2026 09:00'), findsOneWidget);
  });

  testWidgets('journal vide : message dédié', (tester) async {
    when(() => getActivityLogs(limit: any(named: 'limit'))).thenAnswer((_) async => const Right([]));
    await pumpScreen(tester);

    expect(find.text(AppTexts.logEmpty), findsOneWidget);
  });

  testWidgets('échec de chargement : message d\'erreur du journal', (tester) async {
    when(() => getActivityLogs(limit: any(named: 'limit')))
        .thenAnswer((_) async => const Left(DatabaseFailure(message: AppTexts.logLoadError)));
    await pumpScreen(tester);

    expect(find.text(AppTexts.logLoadError), findsOneWidget);
  });
}
