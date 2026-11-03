import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:mepov/features/product/domain/usecases/get_product_stats.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_stats_bloc.dart';
import 'package:mepov/features/product/presentation/views/product_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockGetProductStats extends Mock implements GetProductStats {}

void main() {
  late _MockProductBloc productBloc;
  late _MockGetProductStats getProductStats;

  final products = [
    Product(id: 'p1', name: 'Riz 5 kg', price: 1000, purchasePrice: 600, quantity: 3, createdAt: DateTime(2026, 9)),
    Product(id: 'p2', name: 'Sel', price: 500, quantity: 2, createdAt: DateTime(2026, 9)),
  ];

  const stats = ProductStats(
    bestSellers: [ProductSalesStat(productId: 'p1', productName: 'Riz 5 kg', quantitySold: 4, revenue: 3600)],
  );

  setUpAll(() {
    initializeDateFormatting('fr_FR');
    registerFallbackValue(ProductSalesSort.quantity);
  });

  setUp(() {
    productBloc = _MockProductBloc();
    getProductStats = _MockGetProductStats();
    whenListen(productBloc, const Stream<ProductState>.empty(), initialState: ProductLoaded(products));
    sl.registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin));
    sl.registerFactory<ProductStatsBloc>(() => ProductStatsBloc(getProductStats: getProductStats));
  });

  tearDown(() => sl.reset());

  void answer(Either<Failure, ProductStats> result) => when(
    () => getProductStats(from: any(named: 'from'), to: any(named: 'to'), sort: any(named: 'sort')),
  ).thenAnswer((_) async => result);

  Future<void> openStats(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<ProductBloc>.value(value: productBloc, child: const ProductScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.productTabStats));
    await tester.pumpAndSettle();
  }

  testWidgets('ouverte depuis le tableau de bord : liste filtrée sur le stock faible', (tester) async {
    whenListen(
      productBloc,
      const Stream<ProductState>.empty(),
      initialState: ProductLoaded([
        ...products,
        Product(id: 'p3', name: 'Huile', price: 1500, quantity: 0, createdAt: DateTime(2026, 9)),
      ]),
    );
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<ProductBloc>.value(value: productBloc, child: const ProductScreen(lowStockOnly: true)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Huile'), findsOneWidget);
    expect(find.text('Riz 5 kg'), findsNothing);
  });

  testWidgets('premier chargement : mois en cours, par quantité ; cartes et panneaux', (tester) async {
    answer(const Right(stats));
    await openStats(tester);

    final (from, to) = DatePreset.thisMonth.range();
    verify(() => getProductStats(from: from, to: to, sort: ProductSalesSort.quantity)).called(1);

    // Valeur au prix d'achat : seul Riz en a un (3 × 600) ; Sel est signalé.
    expect(find.text(Convert.numberToDisplay(1800)), findsOneWidget);
    expect(find.text(AppTexts.productStatsMissingPurchasePrice(1)), findsOneWidget);
    expect(find.text(Convert.numberToDisplay(4000)), findsOneWidget);

    expect(find.text('Riz 5 kg'), findsOneWidget);
    expect(find.text(AppTexts.productStatsUnits(4)), findsOneWidget);
    expect(find.text(Convert.numberToDisplay(3600)), findsOneWidget);
    // Panneaux vides : affichés avec leur message.
    expect(find.text(AppTexts.productStatsNoProducts), findsOneWidget);
    expect(find.text(AppTexts.productStatsNoLowStock), findsOneWidget);
    expect(find.text(AppTexts.productStatsNoLowMovement), findsOneWidget);
  });

  testWidgets('échec : message et « Réessayer » qui relance le chargement', (tester) async {
    answer(const Left(DatabaseFailure()));
    await openStats(tester);

    expect(find.text(const DatabaseFailure().message), findsOneWidget);

    answer(const Right(stats));
    await tester.tap(find.text(AppTexts.retry));
    await tester.pumpAndSettle();

    expect(find.text('Riz 5 kg'), findsOneWidget);
  });

  testWidgets('« Par chiffre d\'affaires » recharge avec ce critère', (tester) async {
    answer(const Right(stats));
    await openStats(tester);

    await tester.tap(find.text(AppTexts.productStatsSortRevenue));
    await tester.pumpAndSettle();

    final (from, to) = DatePreset.thisMonth.range();
    verify(() => getProductStats(from: from, to: to, sort: ProductSalesSort.revenue)).called(1);
  });

  testWidgets('« Rafraîchir » recharge les articles et les statistiques', (tester) async {
    answer(const Right(stats));
    await openStats(tester);
    clearInteractions(getProductStats);
    clearInteractions(productBloc);

    await tester.tap(find.byTooltip('Rafraîchir'));
    await tester.pumpAndSettle();

    verify(() => productBloc.add(const LoadProductsRequested())).called(1);
    verify(
      () => getProductStats(from: any(named: 'from'), to: any(named: 'to'), sort: ProductSalesSort.quantity),
    ).called(1);
  });
}
