import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_settings.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_cash_change.dart';
import 'package:mepov/features/sale/presentation/views/sale_payment_parts.dart';
import 'package:mepov/features/sale/presentation/views/sale_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockCartBloc extends MockBloc<CartEvent, CartState> implements CartBloc {}

class _MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockClientBloc extends MockBloc<ClientEvent, ClientState> implements ClientBloc {}

class _MockTicketSettings extends Mock implements SaleTicketSettings {}

/// Écran de vente entier, souris et mode Windows : le curseur revient dans la recherche, pour la douchette.
void main() {
  const rice = SaleItem(id: '', saleId: '', productId: 'p1', productName: 'Riz 5 kg', quantity: 1, unitPrice: 4500);
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);

  late _MockCartBloc cartBloc;
  late StreamController<CartState> cartStates;
  late StreamController<SaleState> saleStates;

  setUp(() {
    cartBloc = _MockCartBloc();
    cartStates = StreamController<CartState>.broadcast();
    whenListen(cartBloc, cartStates.stream, initialState: const CartReady([rice]));
    final saleBloc = _MockSaleBloc();
    saleStates = StreamController<SaleState>.broadcast();
    whenListen(saleBloc, saleStates.stream, initialState: SaleInitial());
    final settings = _MockTicketSettings();
    when(settings.printAfterSale).thenAnswer((_) async => false);
    sl
      ..registerFactory<SaleBloc>(() => saleBloc)
      ..registerSingleton<SaleTicketSettings>(settings)
      ..registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin));
    addTearDown(cartStates.close);
    addTearDown(saleStates.close);
    addTearDown(sl.reset);
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    final productBloc = _MockProductBloc();
    when(() => productBloc.state).thenReturn(
      ProductLoaded([Product(id: 'p1', name: 'Riz', price: 4500, quantity: 50, createdAt: DateTime(2026))]),
    );
    final clientBloc = _MockClientBloc();
    when(() => clientBloc.state).thenReturn(const ClientLoaded([]));
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CartBloc>.value(value: cartBloc),
          BlocProvider<ProductBloc>.value(value: productBloc),
          BlocProvider<ClientBloc>.value(value: clientBloc),
        ],
        child: const MaterialApp(home: Scaffold(body: SaleScreen())),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder fieldIn(Type type) => find.descendant(of: find.byType(type), matching: find.byType(EditableText));

  bool focused(WidgetTester tester, Finder field) => tester.widget<EditableText>(field).focusNode.hasPrimaryFocus;

  bool searchFocused(WidgetTester tester) => focused(tester, fieldIn(AppSearchField));

  Future<void> click(WidgetTester tester, Finder target) async {
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  testWidgets('clic sur les boutons du panier : le curseur revient dans la recherche', (tester) async {
    await pumpScreen(tester);
    expect(searchFocused(tester), isTrue);
    for (final target in [
      find.text(AppTexts.saleCash),
      find.bySemanticsLabel(AppTexts.saleQuantityIncrease),
      find.text(AppTexts.saleRefund),
      find.byType(FilledButton),
    ]) {
      await click(tester, target);
      if (find.byType(AlertDialog).evaluate().isNotEmpty) await click(tester, find.text(AppTexts.cancel));
      expect(searchFocused(tester), isTrue, reason: '$target');
    }
  }, variant: windows);

  testWidgets('montant reçu : garde le curseur pendant la saisie, le rend au clic suivant', (tester) async {
    await pumpScreen(tester);
    await click(tester, find.text(AppTexts.saleCash));
    await click(tester, fieldIn(SaleCashChange));
    await tester.enterText(fieldIn(SaleCashChange), '5000');
    await tester.pumpAndSettle();
    expect(focused(tester, fieldIn(SaleCashChange)), isTrue);

    await click(tester, find.text(AppTexts.saleCard));
    expect(searchFocused(tester), isTrue);
  }, variant: windows);

  testWidgets('quantité saisie dans le panier : Entrée la valide et rend le curseur', (tester) async {
    await pumpScreen(tester);
    await click(tester, find.bySemanticsLabel(RegExp('^${AppTexts.productQuantity}\n1')));
    expect(searchFocused(tester), isFalse);

    await tester.enterText(find.byWidgetPredicate((w) => w is EditableText && w.focusNode.hasFocus), '4');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    verify(() => cartBloc.add(const CartQuantityUpdated(productId: 'p1', quantity: 4))).called(1);
    expect(searchFocused(tester), isTrue);
  }, variant: windows);

  testWidgets('plusieurs modes : le montant garde le curseur', (tester) async {
    await pumpScreen(tester);
    await click(tester, find.text(AppTexts.saleSplitPayment));
    final amount = fieldIn(SalePaymentLine).first;
    await click(tester, amount);
    expect(focused(tester, amount), isTrue);
  }, variant: windows);

  testWidgets('fenêtre ouverte : elle garde le curseur, rendu à la recherche à sa fermeture', (tester) async {
    await pumpScreen(tester);
    await click(tester, find.text(AppTexts.saleGlobalDiscount));
    expect(focused(tester, find.descendant(of: find.byType(Dialog), matching: find.byType(EditableText))), isTrue);

    await click(tester, find.text(AppTexts.cancel));
    expect(searchFocused(tester), isTrue);
  }, variant: windows);

  testWidgets('vente enregistrée depuis le montant reçu (F12) : prêt pour le client suivant', (tester) async {
    await pumpScreen(tester);
    await click(tester, find.text(AppTexts.saleCash));
    await click(tester, fieldIn(SaleCashChange));
    expect(searchFocused(tester), isFalse);

    saleStates.add(const SaleCreated(SaleType.sale));
    when(() => cartBloc.state).thenReturn(const CartReady([]));
    cartStates.add(const CartReady([]));
    await tester.pumpAndSettle();
    expect(searchFocused(tester), isTrue);
  }, variant: windows);

  testWidgets('au clavier : Tab quitte la recherche, le curseur ne revient pas tout seul', (tester) async {
    await pumpScreen(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(searchFocused(tester), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(searchFocused(tester), isFalse);
  }, variant: windows);
}
