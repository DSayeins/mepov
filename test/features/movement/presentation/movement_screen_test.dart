import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/movement/domain/usecases/create_movement.dart';
import 'package:mepov/features/movement/domain/usecases/export_movements.dart';
import 'package:mepov/features/movement/domain/usecases/get_movements_by_product.dart';
import 'package:mepov/features/movement/domain/usecases/update_movement.dart';
import 'package:mepov/features/movement/presentation/bloc/movement_bloc.dart';
import 'package:mepov/features/movement/presentation/views/movement_screen.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetMovements extends Mock implements GetMovementsByProduct {}

class _MockCreateMovement extends Mock implements CreateMovement {}

class _MockLog extends Mock implements ActivityLogService {}

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

void main() {
  late _MockGetMovements getMovements;
  late _MockCreateMovement createMovement;
  late _MockUpdateMovement updateMovement;
  late _MockProductBloc productBloc;

  final rice = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 10, createdAt: DateTime(2026, 10));
  final entry = Movement(
    id: 'm1',
    productId: 'p1',
    type: MovementType.stockIn,
    quantity: 7,
    reason: 'Réassort',
    createdAt: DateTime(2026, 10, 13, 9),
  );

  setUpAll(() {
    initializeDateFormatting('fr_FR');
    registerFallbackValue(entry);
    registerFallbackValue(ActivityAction.login);
  });

  setUp(() {
    getMovements = _MockGetMovements();
    createMovement = _MockCreateMovement();
    updateMovement = _MockUpdateMovement();
    productBloc = _MockProductBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([rice]));
    final log = _MockLog();
    when(() => log.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
    sl.registerFactory<MovementBloc>(
      () => MovementBloc(
        getMovementsByProduct: getMovements,
        createMovement: createMovement,
        updateMovement: updateMovement,
        exportMovements: _MockExportMovements(),
        activityLogService: log,
      ),
    );
  });

  tearDown(() => sl.reset());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // ProductBloc au-dessus de MaterialApp, comme dans main.dart : les dialogues y ont accès.
    await tester.pumpWidget(
      BlocProvider<ProductBloc>.value(
        value: productBloc,
        child: const MaterialApp(home: Scaffold(body: MovementScreen(productId: 'p1'))),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('premier chargement en échec : message et « Réessayer » qui relance', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => const Left(DatabaseFailure()));
    await pumpScreen(tester);

    expect(find.text(AppTexts.retry), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    await tester.tap(find.text(AppTexts.retry));
    await tester.pumpAndSettle();

    expect(find.text('Réassort'), findsOneWidget);
  });

  testWidgets('formulaire : une sortie supérieure au stock est refusée', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    await pumpScreen(tester);

    await tester.tap(find.text(AppTexts.movementAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.movementStockOut).last);
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, '11');
    await tester.tap(find.text(AppTexts.add));
    await tester.pump();

    expect(find.text(AppTexts.movementInsufficientStock(10)), findsOneWidget);
    verifyNever(() => createMovement(any()));
  });

  testWidgets('formulaire : un ajustement à 0 est accepté (inventaire sans reste)', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    when(() => createMovement(any())).thenAnswer((_) async => const Right(unit));
    await pumpScreen(tester);

    await tester.tap(find.text(AppTexts.movementAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.movementAdjustment).last);
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text(AppTexts.add));
    await tester.pumpAndSettle();

    final created = verify(() => createMovement(captureAny())).captured.single as Movement;
    expect(created.type, MovementType.adjustment);
    expect(created.quantity, 0);
  });

  testWidgets('formulaire : une entrée à 0 reste refusée', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    await pumpScreen(tester);

    await tester.tap(find.text(AppTexts.movementAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text(AppTexts.add));
    await tester.pump();

    expect(find.text(AppTexts.equalToZero), findsOneWidget);
    verifyNever(() => createMovement(any()));
  });

  testWidgets('l\'en-tête affiche le stock actuel du produit', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    await pumpScreen(tester);

    expect(find.text(AppTexts.movementCurrentStock(10)), findsOneWidget);
  });

  testWidgets('après un mouvement enregistré, les produits sont rechargés (stock à jour)', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    when(() => createMovement(any())).thenAnswer((_) async => const Right(unit));
    await pumpScreen(tester);
    verifyNever(() => productBloc.add(const LoadProductsRequested()));

    BlocProvider.of<MovementBloc>(tester.element(find.text('Réassort'))).add(CreateMovementRequested(entry));
    await tester.pumpAndSettle();

    verify(() => productBloc.add(const LoadProductsRequested())).called(1);
  });

  testWidgets('mouvements automatiques : non modifiables, motif lisible', (tester) async {
    final sale = Movement(
      id: 'm2', productId: 'p1', type: MovementType.stockOut, quantity: 2, source: MovementSource.sale,
      reason: 'vente #3f9c2a1b-0000-4000-8000-123456789abc', createdAt: DateTime(2026, 10, 13, 10),
    );
    final transfer = Movement(
      id: 'm3', productId: 'p1', type: MovementType.stockIn, quantity: 4, source: MovementSource.transfer,
      origin: 'Boutique B', createdAt: DateTime(2026, 10, 13, 11),
    );
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry, sale, transfer]));
    await pumpScreen(tester);

    // Seul le mouvement saisi à la main (entry) a un bouton de modification.
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.text('${AppTexts.movementSourceSale} #3f9c2a1b'), findsOneWidget);
    expect(find.text(AppTexts.movementSourceTransfer), findsOneWidget);
  });

  testWidgets('échec d\'une création : la liste chargée reste affichée', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    when(() => createMovement(any())).thenAnswer((_) async => const Left(DatabaseFailure()));
    await pumpScreen(tester);

    final bloc = BlocProvider.of<MovementBloc>(tester.element(find.text('Réassort')));
    bloc.add(CreateMovementRequested(entry.copyWith(id: 'm2')));
    await tester.pumpAndSettle();

    expect(find.text('Réassort'), findsOneWidget);
    expect(find.text(AppTexts.retry), findsNothing);
    // Pas de message au centre : l'échec est signalé par la notification.
    expect(find.text(const DatabaseFailure().message), findsOneWidget);
  });

  testWidgets('modification : un champ vidé est effacé', (tester) async {
    final withOrigin = entry.copyWith(origin: 'Fournisseur A');
    when(() => getMovements(any())).thenAnswer((_) async => Right([withOrigin]));
    when(() => updateMovement(any())).thenAnswer((_) async => const Right(unit));
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    // En modification : origine, destination, motif (pas de quantité).
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.enterText(find.byType(TextFormField).last, '');
    await tester.tap(find.text(AppTexts.save));
    await tester.pumpAndSettle();

    final updated = verify(() => updateMovement(captureAny())).captured.single as Movement;
    expect(updated.origin, isNull);
    expect(updated.reason, isNull);
    expect(updated.quantity, 7);
  });

  testWidgets('retour sans page précédente (arrivée directe) : liste des articles', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => Right([entry]));
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.productMovementsOf('p1'),
      routes: [
        GoRoute(path: AppRoutes.products, builder: (_, _) => const Scaffold(body: Text('articles'))),
        GoRoute(
          path: AppRoutes.productMovements,
          builder: (_, state) => Scaffold(body: MovementScreen(productId: state.pathParameters['id']!)),
        ),
      ],
    );
    await tester.pumpWidget(
      BlocProvider<ProductBloc>.value(value: productBloc, child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('articles'), findsOneWidget);
  });

  testWidgets('premier chargement en échec : message affiché une seule fois (pas de notification)', (tester) async {
    when(() => getMovements(any())).thenAnswer((_) async => const Left(DatabaseFailure()));
    await pumpScreen(tester);

    expect(find.text(const DatabaseFailure().message), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });
}

class _MockUpdateMovement extends Mock implements UpdateMovement {}

class _MockExportMovements extends Mock implements ExportMovements {}
