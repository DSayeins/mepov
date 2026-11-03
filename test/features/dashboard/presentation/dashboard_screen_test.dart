import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:mepov/features/dashboard/presentation/views/dashboard_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetDashboard extends Mock implements GetDashboard {}

void main() {
  late _MockGetDashboard getDashboard;
  late UserService userService;

  const data = DashboardData(
    salesCount: 3,
    clientsCount: 2,
    ca: 12000,
    totalEncaisse: 9000,
    creditsCount: 1,
    creditsAmount: 3000,
    lowStockCount: 2,
    topProducts: [],
    recentSales: [],
    stats: {},
  );

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    getDashboard = _MockGetDashboard();
    userService = UserService()..set('Admin', UserRole.admin);
    sl.registerSingleton<UserService>(userService);
    sl.registerFactory<DashboardBloc>(() => DashboardBloc(getDashboard: getDashboard));
    when(() => getDashboard()).thenAnswer((_) async => const Right(data));
  });

  tearDown(() => sl.reset());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: DashboardScreen())));
    await tester.pumpAndSettle();
  }

  double rowOf(WidgetTester tester, String label) => tester.getTopLeft(find.text(label.toUpperCase())).dy;

  testWidgets('administrateur : six cartes en deux rangées pleines de trois', (tester) async {
    await pumpScreen(tester);

    final first = rowOf(tester, AppTexts.dashboardSales);
    expect(rowOf(tester, AppTexts.dashboardCA), first);
    expect(rowOf(tester, AppTexts.dashboardEncaisse), first);
    final second = rowOf(tester, AppTexts.dashboardClients);
    expect(second, greaterThan(first));
    expect(rowOf(tester, AppTexts.dashboardCredits), second);
    expect(rowOf(tester, AppTexts.dashboardLowStock), second);
  });

  testWidgets('caissier : sans montants, quatre cartes sur une seule rangée', (tester) async {
    userService.set('Caissier', UserRole.cashier);
    await pumpScreen(tester);

    expect(find.text(AppTexts.dashboardCA.toUpperCase()), findsNothing);
    final row = rowOf(tester, AppTexts.dashboardSales);
    for (final label in [AppTexts.dashboardClients, AppTexts.dashboardCredits, AppTexts.dashboardLowStock]) {
      expect(rowOf(tester, label), row, reason: label);
    }
  });
}
