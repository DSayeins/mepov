import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/presentation/views/expense_screen.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:mepov/features/movement/presentation/bloc/movement_bloc.dart';
import 'package:mepov/features/movement/presentation/views/movement_screen.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/views/product_screen.dart';
import 'package:mepov/features/promotion/presentation/bloc/promotion_bloc.dart';
import 'package:mepov/features/promotion/presentation/views/promotion_screen.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';
import 'package:mepov/features/server/presentation/views/server_screen.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_screen.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';
import 'package:mepov/features/user/presentation/views/user_form_dialog.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockUserBloc extends MockBloc<UserEvent, UserState> implements UserBloc {}

class _MockServerBloc extends MockBloc<ServerEvent, ServerState> implements ServerBloc {}

class _MockMovementBloc extends MockBloc<MovementEvent, MovementState> implements MovementBloc {}

class _MockExpenseBloc extends MockBloc<ExpenseEvent, ExpenseState> implements ExpenseBloc {}

class _MockCategoryBloc extends MockBloc<ExpenseCategoryEvent, ExpenseCategoryState> implements ExpenseCategoryBloc {}

class _MockTransferBloc extends MockBloc<TransferEvent, TransferState> implements TransferBloc {}

class _MockDestinationBloc extends MockBloc<DestinationEvent, DestinationState> implements DestinationBloc {}

class _MockPromotionBloc extends MockBloc<PromotionEvent, PromotionState> implements PromotionBloc {}

/// À l'ouverture d'une fenêtre de saisie, le curseur est dans son premier champ (mode Windows, à la souris).
void main() {
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);
  final rice = Product(id: 'p1', name: 'Riz', price: 4500, quantity: 50, createdAt: DateTime(2026));

  final addInDialog = find.descendant(
    of: find.byType(Dialog),
    matching: find.widgetWithText(FilledButton, AppTexts.add),
  );
  late _MockProductBloc productBloc;

  setUpAll(() async {
    registerFallbackValue(const LoadProductsRequested());
    registerFallbackValue(const LoadExpensesRequested());
    await initializeDateFormatting('fr_FR');
    // Vraie police : celle des tests, plus large, fait déborder les dialogues.
    final sora = FontLoader('Sora')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Sora-Regular.ttf').readAsBytesSync())));
    await sora.load();
  });

  setUp(() => sl.registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin)));

  tearDown(() => sl.reset());

  Future<void> open(WidgetTester tester, Widget screen, Finder button) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    productBloc = _MockProductBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([rice]));
    await tester.pumpWidget(
      BlocProvider<ProductBloc>.value(
        value: productBloc,
        child: MaterialApp(theme: AppTheme.light, home: Scaffold(body: screen)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(button, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  /// Le champ de texte sous [label] a le curseur.
  void expectCursorIn(WidgetTester tester, String label) {
    final field = find.descendant(
      of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(field).focusNode.hasPrimaryFocus, isTrue, reason: label);
  }

  testWidgets('article : nom', (tester) async {
    await open(tester, const ProductScreen(), find.widgetWithIcon(FilledButton, Icons.add_rounded).first);
    expectCursorIn(tester, AppTexts.productName);

    // Saisie en série : « Ajouter » vide les champs et ramène le curseur au nom.
    final fields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField));
    await tester.enterText(fields.at(0), 'Sucre');
    await tester.enterText(fields.at(1), '800');
    await tester.tap(addInDialog, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    verify(() => productBloc.add(any(that: isA<CreateProductRequested>()))).called(1);
    expect(find.text('Sucre'), findsNothing);
    expectCursorIn(tester, AppTexts.productName);
  }, variant: windows);

  testWidgets('utilisateur : nom', (tester) async {
    final bloc = _MockUserBloc();
    when(() => bloc.state).thenReturn(UserInitial());
    await open(
      tester,
      BlocProvider<UserBloc>.value(
        value: bloc,
        child: Builder(builder: (c) => TextButton(onPressed: () => UserFormDialog.show(c), child: const Text('ouvrir'))),
      ),
      find.text('ouvrir'),
    );
    expectCursorIn(tester, AppTexts.userNameLabel);
  }, variant: windows);

  testWidgets('serveur : nom', (tester) async {
    final bloc = _MockServerBloc();
    when(() => bloc.state).thenReturn(const ServerLoaded([]));
    sl.registerFactory<ServerBloc>(() => bloc);
    await open(tester, const ServerScreen(), find.text(AppTexts.serverAdd).first);
    expectCursorIn(tester, AppTexts.serverNameLabel);
  }, variant: windows);

  Future<void> openMovement(WidgetTester tester, Finder button, [MovementType type = MovementType.stockIn]) async {
    final bloc = _MockMovementBloc();
    final movement = Movement(
      id: 'm1',
      productId: 'p1',
      type: type,
      quantity: 7,
      createdAt: DateTime(2026, 10, 13, 9),
    );
    when(() => bloc.state).thenReturn(MovementLoaded([movement]));
    sl.registerFactory<MovementBloc>(() => bloc);
    await open(tester, const MovementScreen(productId: 'p1'), button);
  }

  testWidgets('mouvement : quantité', (tester) async {
    await openMovement(tester, find.text(AppTexts.movementAdd));
    expectCursorIn(tester, AppTexts.productQuantity);
  }, variant: windows);

  testWidgets('modification d\'une entrée : origine', (tester) async {
    await openMovement(tester, find.byIcon(Icons.edit_outlined).first);
    expectCursorIn(tester, AppTexts.movementOrigin);
  }, variant: windows);

  testWidgets('modification d\'une sortie : destination (origine grisée)', (tester) async {
    await openMovement(tester, find.byIcon(Icons.edit_outlined).first, MovementType.stockOut);
    expectCursorIn(tester, AppTexts.movementDestination);
  }, variant: windows);

  testWidgets('dépense : liste des catégories, ouverte par Entrée', (tester) async {
    final expenseBloc = _MockExpenseBloc();
    when(() => expenseBloc.state).thenReturn(const ExpenseLoaded([]));
    final categoryBloc = _MockCategoryBloc();
    when(() => categoryBloc.state).thenReturn(
      ExpenseCategoryLoaded([ExpenseCategory(id: 'k1', name: 'Transport', createdAt: DateTime(2026))]),
    );
    sl
      ..registerFactory<ExpenseBloc>(() => expenseBloc)
      ..registerFactory<ExpenseCategoryBloc>(() => categoryBloc);
    await open(tester, const ExpenseScreen(), find.widgetWithIcon(FilledButton, Icons.add_rounded).first);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Transport').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Transport').hitTestable());
    await tester.pumpAndSettle();

    // Saisie en série : « Ajouter » garde la catégorie et y ramène le curseur.
    await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField)).last, '500');
    await tester.pump();
    await tester.tap(addInDialog, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    verify(() => expenseBloc.add(any(that: isA<CreateExpenseRequested>()))).called(1);
    final category = tester.element(find.byType(DropdownButtonFormField<ExpenseCategory>));
    var inside = false;
    primaryFocus!.context!.visitAncestorElements((e) => !(inside = e == category));
    expect(inside, isTrue);
  }, variant: windows);

  testWidgets('envoi d\'un transfert : liste des boutiques, ouverte par Entrée', (tester) async {
    final transferBloc = _MockTransferBloc();
    when(() => transferBloc.state).thenReturn(const HistoryLoaded([]));
    final destinationBloc = _MockDestinationBloc();
    when(() => destinationBloc.state).thenReturn(const DestinationLoaded([Shop(id: 'b1', name: 'Boutique Nord')]));
    sl
      ..registerFactory<TransferBloc>(() => transferBloc)
      ..registerFactory<DestinationBloc>(() => destinationBloc);
    await open(tester, const TransferScreen(), find.text(AppTexts.transferSend));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Boutique Nord').hitTestable(), findsOneWidget);
  }, variant: windows);

  testWidgets('promotion : choix des articles, ouvert par Entrée', (tester) async {
    final bloc = _MockPromotionBloc();
    when(() => bloc.state).thenReturn(const PromotionLoaded([]));
    sl.registerFactory<PromotionBloc>(() => bloc);
    await open(tester, const PromotionScreen(), find.text(AppTexts.promotionAdd).first);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsOneWidget);
  }, variant: windows);
}
