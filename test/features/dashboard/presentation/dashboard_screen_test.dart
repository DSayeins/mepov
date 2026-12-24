import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:mepov/features/dashboard/presentation/views/dashboard_screen.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_detail_panel.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetDashboard extends Mock implements GetDashboard {}

class _MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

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

  /// Tableau de bord dans un routeur ; les destinations affichent leur adresse complète.
  Future<void> pumpRouted(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget destination(GoRouterState state) => Scaffold(body: Text('ouvert : ${state.uri}'));
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const Scaffold(body: DashboardScreen())),
        GoRoute(path: AppRoutes.credits, builder: (_, state) => destination(state)),
        GoRoute(path: AppRoutes.products, builder: (_, state) => destination(state)),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets("« Crédits en attente » ouvre l'écran Crédits", (tester) async {
    await pumpRouted(tester);
    await tester.tap(find.text(AppTexts.dashboardCredits.toUpperCase()));
    await tester.pumpAndSettle();
    expect(find.text('ouvert : ${AppRoutes.credits}'), findsOneWidget);
  });

  testWidgets('« Stock faible » ouvre les articles filtrés sur le stock faible', (tester) async {
    await pumpRouted(tester);
    await tester.tap(find.text(AppTexts.dashboardLowStock.toUpperCase()));
    await tester.pumpAndSettle();
    expect(find.text('ouvert : ${AppRoutes.productsLowStock}'), findsOneWidget);
  });

  testWidgets("au clavier : Tab jusqu'à la carte, Entrée l'ouvre", (tester) async {
    await pumpRouted(tester);
    // Ordre de tabulation : bouton Rafraîchir, puis les cartes cliquables.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('ouvert : ${AppRoutes.credits}'), findsOneWidget);
  });

  testWidgets("graphique : titré avec ce qu'il mesure et l'année, axe des montants", (tester) async {
    when(() => getDashboard()).thenAnswer(
      (_) async => const Right(
        DashboardData(
          salesCount: 0, clientsCount: 0, ca: 0, totalEncaisse: 0, creditsCount: 0, creditsAmount: 0,
          lowStockCount: 0, topProducts: [], recentSales: [], stats: {1: 40000},
        ),
      ),
    );
    await pumpScreen(tester);

    expect(find.text(AppTexts.dashboardMonthlyRevenue(DateTime.now().year)), findsOneWidget);
    // maxY = 48 000, graduations tous les 12 000.
    expect(find.text(Convert.numberToDisplay(12000)), findsOneWidget);
    // Lecteur d'écran : les montants par mois, à la place du dessin.
    expect(find.bySemanticsLabel('Jan : ${Convert.numberToDisplay(40000)}'), findsOneWidget);
  });

  testWidgets('rafraîchissement : les chiffres restent affichés sous une barre de progression', (tester) async {
    await pumpScreen(tester);
    final pending = Completer<Either<Failure, DashboardData>>();
    when(() => getDashboard()).thenAnswer((_) => pending.future);

    await tester.tap(find.byTooltip('Rafraîchir'));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text(AppTexts.dashboardSales.toUpperCase()), findsOneWidget);

    pending.complete(const Right(data));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('échec : message de la base et « Réessayer » qui recharge', (tester) async {
    when(() => getDashboard()).thenAnswer((_) async => const Left(DatabaseFailure()));
    await pumpScreen(tester);
    expect(find.text(const DatabaseFailure().message), findsOneWidget);

    when(() => getDashboard()).thenAnswer((_) async => const Right(data));
    await tester.tap(find.text(AppTexts.retry));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.dashboardSales.toUpperCase()), findsOneWidget);
  });

  testWidgets('valeurs des cartes Crédits et Stock faible', (tester) async {
    await pumpScreen(tester);
    expect(find.text(AppTexts.dashboardCreditsValue(1, Convert.numberToDisplay(3000))), findsOneWidget);
    expect(find.text(AppTexts.dashboardLowStockValue(2)), findsOneWidget);
    expect(AppTexts.dashboardLowStockValue(2), '2 articles');
    expect(AppTexts.dashboardCreditsValue(1, '3 000'), '1 crédit · 3 000');
  });

  group('dernière vente', () {
    final recentSale = Sale(
      id: 's1',
      type: SaleType.sale,
      status: SaleStatus.completed,
      total: 3000,
      createdAt: DateTime(2026, 11, 15, 10),
      items: const [SaleItem(id: 'i1', saleId: 's1', productId: 'p1', productName: 'Riz 5 kg', quantity: 3, unitPrice: 1000)],
      payments: const [],
    );

    setUp(() {
      final saleBloc = _MockSaleBloc();
      whenListen(saleBloc, const Stream<SaleState>.empty(), initialState: SaleInitial());
      sl.registerFactory<SaleBloc>(() => saleBloc);
      when(() => getDashboard()).thenAnswer(
        (_) async => Right(
          DashboardData(
            salesCount: 1, clientsCount: 0, ca: 3000, totalEncaisse: 3000, creditsCount: 0, creditsAmount: 0,
            lowStockCount: 0, topProducts: const [], recentSales: [recentSale], stats: const {},
          ),
        ),
      );
    });

    testWidgets('administrateur : un clic ouvre le détail de la vente', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.text(Convert.numberToDisplay(3000)).last);
      await tester.pumpAndSettle();

      expect(find.byType(SaleDetailPanel), findsOneWidget);
      expect(find.text('Riz 5 kg'), findsOneWidget);
    });

    testWidgets("caissier : la ligne ne s'ouvre pas", (tester) async {
      userService.set('Caissier', UserRole.cashier);
      await pumpScreen(tester);
      await tester.tap(find.text(Convert.numberToDisplay(3000)).last);
      await tester.pumpAndSettle();

      expect(find.byType(SaleDetailPanel), findsNothing);
    });
  });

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
