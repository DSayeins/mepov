import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/sidebar_settings.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/cores/widgets/app_date_filter_bar.dart';
import 'package:mepov/cores/widgets/app_filter_chip.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/cores/widgets/app_tab_button.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_screen.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/client/presentation/views/client_screen.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/presentation/views/expense_screen.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_stats_bloc.dart';
import 'package:mepov/features/product/presentation/views/product_screen.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_settings.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_history_view.dart';
import 'package:mepov/features/sale/presentation/views/sale_screen.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreditCount extends MockCubit<int> implements CreditCountCubit {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSyncBloc extends MockBloc<SyncEvent, SyncState> implements SyncBloc {}

class _MockClosureGuard extends Mock implements ClosureGuard {}

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockClientBloc extends MockBloc<ClientEvent, ClientState> implements ClientBloc {}

class _MockCartBloc extends MockBloc<CartEvent, CartState> implements CartBloc {}

class _MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

class _MockCashierBloc extends MockBloc<CashierEvent, CashierState> implements CashierBloc {}

class _MockExpenseBloc extends MockBloc<ExpenseEvent, ExpenseState> implements ExpenseBloc {}

class _MockCategoryBloc extends MockBloc<ExpenseCategoryEvent, ExpenseCategoryState> implements ExpenseCategoryBloc {}

class _MockTransferBloc extends MockBloc<TransferEvent, TransferState> implements TransferBloc {}

class _MockDestinationBloc extends MockBloc<DestinationEvent, DestinationState> implements DestinationBloc {}

class _MockStatsBloc extends MockBloc<ProductStatsEvent, ProductStatsState> implements ProductStatsBloc {}

class _MockTicketSettings extends Mock implements SaleTicketSettings {}

/// Vrais écrans dans le vrai shell : les réglages d'une section survivent au passage par une autre.
void main() {
  late GoRouter router;
  late SyncStatusService syncStatus;
  late _MockProductBloc productBloc;
  late _MockTransferBloc transferBloc;
  late _MockCategoryBloc categoryBloc;

  final rice = Product(id: 'p1', name: 'Riz', price: 4500, quantity: 50, createdAt: DateTime(2026));
  final oil = Product(id: 'p2', name: 'Huile', price: 1200, quantity: 1, alertThreshold: 5, createdAt: DateTime(2026));

  final rent = ExpenseCategory(id: 'c1', name: 'Loyer', createdAt: DateTime(2026));

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    syncStatus = SyncStatusService();
    FlutterSecureStorage.setMockInitialValues({});
    productBloc = _MockProductBloc();
    transferBloc = _MockTransferBloc();
    categoryBloc = _MockCategoryBloc();
    final saleBloc = _MockSaleBloc();
    final cashierBloc = _MockCashierBloc();
    final expenseBloc = _MockExpenseBloc();
    final destinationBloc = _MockDestinationBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([rice, oil]));
    when(() => transferBloc.state).thenReturn(const HistoryLoaded([]));
    when(() => categoryBloc.state).thenReturn(ExpenseCategoryLoaded([rent]));
    when(() => saleBloc.state).thenReturn(const SaleLoaded([]));
    // L'historique attend un état émis : chaque écran reçoit la liste chargée.
    when(() => saleBloc.stream).thenAnswer((_) => Stream.value(const SaleLoaded([])));
    when(() => cashierBloc.state).thenReturn(const CashierFailure('Panne'));
    when(() => expenseBloc.state).thenReturn(const ExpenseLoaded([]));
    when(() => destinationBloc.state).thenReturn(const DestinationLoaded([]));
    final statsBloc = _MockStatsBloc();
    when(() => statsBloc.state).thenReturn(const ProductStatsFailure('Panne'));
    final ticketSettings = _MockTicketSettings();
    when(ticketSettings.printAfterSale).thenAnswer((_) async => false);
    sl
      ..registerSingleton<SaleTicketSettings>(ticketSettings)
      ..registerSingleton<ClosureGuard>(_MockClosureGuard())
      ..registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin))
      ..registerSingleton<ShopService>(ShopService())
      ..registerSingleton<SidebarSettings>(SidebarSettings(const FlutterSecureStorage()))
      ..registerSingleton<SyncStatusService>(syncStatus)
      ..registerFactory<ProductStatsBloc>(() => statsBloc)
      ..registerFactory<SaleBloc>(() => saleBloc)
      ..registerFactory<CashierBloc>(() => cashierBloc)
      ..registerFactory<ExpenseBloc>(() => expenseBloc)
      ..registerFactory<ExpenseCategoryBloc>(() => categoryBloc)
      ..registerFactory<TransferBloc>(() => transferBloc)
      ..registerFactory<DestinationBloc>(() => destinationBloc);
  });

  tearDown(() => sl.reset());

  Future<void> pumpApp(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final creditCount = _MockCreditCount();
    when(() => creditCount.state).thenReturn(0);
    when(creditCount.load).thenAnswer((_) async {});
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(AuthInitial());
    final syncBloc = _MockSyncBloc();
    when(() => syncBloc.state).thenReturn(SyncInitial());
    final cartBloc = _MockCartBloc();
    when(() => cartBloc.state).thenReturn(const CartReady([]));
    final clientBloc = _MockClientBloc();
    when(() => clientBloc.state).thenReturn(ClientLoaded([Client(id: 'c1', name: 'Awa', createdAt: DateTime(2026))]));

    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: AppRoutes.auth, builder: (_, _) => const Text('connexion')),
        ShellRoute(
          builder: (_, _, child) => AppShell(child: child),
          routes: [
            GoRoute(path: AppRoutes.home, builder: (_, _) => const SizedBox()),
            GoRoute(
              path: AppRoutes.products,
              builder: (_, state) =>
                  ProductScreen(lowStockOnly: state.uri.queryParameters.containsKey(AppRoutes.lowStockParam)),
            ),
            GoRoute(path: AppRoutes.sales, builder: (_, _) => const SaleScreen()),
            GoRoute(path: AppRoutes.clients, builder: (_, _) => const ClientScreen()),
            GoRoute(path: AppRoutes.expenses, builder: (_, _) => const ExpenseScreen()),
            GoRoute(path: AppRoutes.cashier, builder: (_, _) => const CashierScreen()),
            GoRoute(path: AppRoutes.transfers, builder: (_, _) => const TransferScreen()),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CreditCountCubit>.value(value: creditCount),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SyncBloc>.value(value: syncBloc),
          BlocProvider<ProductBloc>.value(value: productBloc),
          BlocProvider<ClientBloc>.value(value: clientBloc),
          BlocProvider<CartBloc>.value(value: cartBloc),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  /// Passe par le tableau de bord, puis revient.
  Future<void> leaveAndReturn(WidgetTester tester, String location) async {
    await go(tester, AppRoutes.home);
    await go(tester, location);
  }

  final search = find.descendant(of: find.byType(AppSearchField), matching: find.byType(TextField));
  String searchText(WidgetTester tester) => tester.widget<TextField>(search).controller!.text;
  DateFilter period(WidgetTester tester) => tester.widget<AppDateFilterBar>(find.byType(AppDateFilterBar)).value;
  Future<void> setPeriod(WidgetTester tester, DateFilter filter) async {
    tester.widget<AppDateFilterBar>(find.byType(AppDateFilterBar)).onChanged(filter);
    await tester.pumpAndSettle();
  }

  const today = DateFilter.preset(DatePreset.today);

  testWidgets('articles : recherche conservée, oubliée à la déconnexion', (tester) async {
    await pumpApp(tester, AppRoutes.products);
    await tester.enterText(search, 'riz');
    await tester.pumpAndSettle();

    await leaveAndReturn(tester, AppRoutes.products);
    expect(searchText(tester), 'riz');
    expect(find.text('Riz'), findsOneWidget);
    expect(find.text('Huile'), findsNothing);

    await go(tester, AppRoutes.auth);
    await go(tester, AppRoutes.products);
    expect(searchText(tester), isEmpty);
    expect(find.text('Huile'), findsOneWidget);
  });

  testWidgets('lien « stock faible » : prime sur la recherche conservée', (tester) async {
    await pumpApp(tester, AppRoutes.products);
    await tester.enterText(search, 'riz');
    await tester.pumpAndSettle();
    await leaveAndReturn(tester, AppRoutes.productsLowStock);

    expect(searchText(tester), isEmpty);
    expect(find.text('Huile'), findsOneWidget);
    expect(find.text('Riz'), findsNothing);
  });

  testWidgets('lien « stock faible » : filtre retiré, il ne revient pas après les statistiques', (tester) async {
    await pumpApp(tester, AppRoutes.productsLowStock);
    await tester.tap(find.text(AppTexts.productStatsLowStock));
    await tester.pumpAndSettle();
    expect(find.text('Riz'), findsOneWidget);

    await tester.tap(find.text(AppTexts.productTabStats));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(AppTabButton, AppTexts.productTabList));
    await tester.pumpAndSettle();
    expect(find.text('Riz'), findsOneWidget);
  });

  testWidgets('filtre stock faible conservé, plus rien en alerte : il peut être retiré', (tester) async {
    await pumpApp(tester, AppRoutes.productsLowStock);
    when(() => productBloc.state).thenReturn(ProductLoaded([rice]));
    await leaveAndReturn(tester, AppRoutes.products);
    expect(find.text('Riz'), findsNothing);

    await tester.tap(find.text(AppTexts.productStatsLowStock));
    await tester.pumpAndSettle();
    expect(find.text('Riz'), findsOneWidget);
  });

  testWidgets('clients : recherche conservée', (tester) async {
    await pumpApp(tester, AppRoutes.clients);
    await tester.enterText(search, 'awa');
    await leaveAndReturn(tester, AppRoutes.clients);
    expect(searchText(tester), 'awa');
  });

  testWidgets('ventes : onglet historique, période et recherche conservés', (tester) async {
    await pumpApp(tester, AppRoutes.sales);
    await tester.tap(find.text(AppTexts.saleHistory));
    await tester.pumpAndSettle();
    await setPeriod(tester, today);
    await tester.enterText(search, 'awa');

    await leaveAndReturn(tester, AppRoutes.sales);
    expect(find.byType(SaleHistoryView), findsOneWidget);
    expect(period(tester), today);
    expect(searchText(tester), 'awa');
  });

  testWidgets('caisse : la recherche repart vide, prête pour la douchette', (tester) async {
    await pumpApp(tester, AppRoutes.sales);
    await tester.enterText(search, 'riz');
    await leaveAndReturn(tester, AppRoutes.sales);
    expect(searchText(tester), isEmpty);
  });

  testWidgets('historique de caisse : période conservée', (tester) async {
    await pumpApp(tester, AppRoutes.cashier);
    await setPeriod(tester, today);
    await leaveAndReturn(tester, AppRoutes.cashier);
    expect(period(tester), today);
  });

  testWidgets('dépenses : période et catégorie conservées ; catégorie supprimée : filtre encore retirable',
      (tester) async {
    await pumpApp(tester, AppRoutes.expenses);
    await setPeriod(tester, today);
    await tester.tap(find.widgetWithText(AppFilterChip, 'Loyer'));
    await tester.pumpAndSettle();
    when(() => categoryBloc.state).thenReturn(const ExpenseCategoryLoaded([]));

    await leaveAndReturn(tester, AppRoutes.expenses);
    expect(period(tester), today);
    expect(tester.widget<AppFilterChip>(find.widgetWithText(AppFilterChip, 'Loyer')).active, isTrue);

    await tester.tap(find.widgetWithText(AppFilterChip, 'Loyer'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppFilterChip, 'Loyer'), findsNothing);
  });

  testWidgets('transferts : onglet « Reçus » conservé et rechargé ; un refus ramène aux envoyés', (tester) async {
    await pumpApp(tester, AppRoutes.transfers);
    await tester.tap(find.text(AppTexts.transferTabReceived));
    await tester.pumpAndSettle();
    await go(tester, AppRoutes.home);
    clearInteractions(transferBloc);
    await go(tester, AppRoutes.transfers);

    expect(find.text(AppTexts.transferEmptyReceived), findsOneWidget);
    verify(() => transferBloc.add(const LoadPendingRequested())).called(1);
    verifyNever(() => transferBloc.add(const LoadHistoryRequested()));

    await go(tester, AppRoutes.home);
    syncStatus.report(const SyncTransferRejected(productName: 'Riz', toShop: 'Est'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.sync_problem_rounded));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.transferEmptyHistory), findsOneWidget);
  });
}
