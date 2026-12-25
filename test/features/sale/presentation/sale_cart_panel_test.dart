import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/widgets/app_pressable.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_settings.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_cart_panel.dart';
import 'package:mepov/features/sale/presentation/views/sale_discount_dialog.dart';
import 'package:mepov/features/sale/presentation/views/sale_payment_parts.dart';
import 'package:mocktail/mocktail.dart';

class _MockCartBloc extends MockBloc<CartEvent, CartState> implements CartBloc {}

class _MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockTicketSettings extends Mock implements SaleTicketSettings {}

class _MockClientBloc extends MockBloc<ClientEvent, ClientState> implements ClientBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const LoadClientsRequested());
    registerFallbackValue(const LoadSalesRequested());
  });

  late _MockCartBloc cartBloc;
  late _MockSaleBloc saleBloc;
  late _MockProductBloc productBloc;
  late _MockTicketSettings ticketSettings;
  late _MockClientBloc clientBloc;
  late StreamController<ClientState> clientStates;

  const rice = SaleItem(id: '', saleId: '', productId: 'p1', productName: 'Riz 5 kg', quantity: 1, unitPrice: 4500);

  setUp(() {
    cartBloc = _MockCartBloc();
    saleBloc = _MockSaleBloc();
    productBloc = _MockProductBloc();
    when(() => cartBloc.state).thenReturn(const CartReady([rice]));
    when(() => saleBloc.state).thenReturn(SaleInitial());
    when(() => productBloc.state).thenReturn(ProductInitial());
    clientBloc = _MockClientBloc();
    clientStates = StreamController<ClientState>.broadcast();
    whenListen(clientBloc, clientStates.stream, initialState: const ClientLoaded([]));
    addTearDown(clientStates.close);
    ticketSettings = _MockTicketSettings();
    when(() => ticketSettings.printAfterSale()).thenAnswer((_) async => false);
    when(() => ticketSettings.setPrintAfterSale(any())).thenAnswer((_) async {});
    sl.registerSingleton<SaleTicketSettings>(ticketSettings);
    addTearDown(() => sl.unregister<SaleTicketSettings>());
  });

  Future<void> pumpPanel(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Comme dans main.dart : les blocs globaux sont au-dessus de MaterialApp, visibles des fenêtres.
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CartBloc>.value(value: cartBloc),
          BlocProvider<SaleBloc>.value(value: saleBloc),
          BlocProvider<ProductBloc>.value(value: productBloc),
          BlocProvider<ClientBloc>.value(value: clientBloc),
        ],
        child: const MaterialApp(home: Scaffold(body: SaleCartPanel())),
      ),
    );
  }

  testWidgets('vider le panier demande confirmation ; annuler ne vide rien', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.byTooltip(AppTexts.saleCartClear));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.saleCartClearConfirm), findsOneWidget);

    await tester.tap(find.text(AppTexts.cancel));
    await tester.pumpAndSettle();
    verifyNever(() => cartBloc.add(const CartCleared()));
  });

  testWidgets('vider le panier après confirmation', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.byTooltip(AppTexts.saleCartClear));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.saleCartClear).last);
    await tester.pumpAndSettle();

    verify(() => cartBloc.add(const CartCleared())).called(1);
  });

  testWidgets("lecteur d'écran : boutons du panier nommés, mode de paiement choisi annoncé", (tester) async {
    await pumpPanel(tester);

    for (final name in [AppTexts.saleQuantityIncrease, AppTexts.saleQuantityDecrease, AppTexts.saleCartRemove]) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
      expect(tester.getSemantics(find.bySemanticsLabel(name)), isSemantics(isButton: true), reason: name);
    }
    expect(find.bySemanticsLabel('${AppTexts.productQuantity}\n1'), findsOneWidget);

    await tester.tap(find.text(AppTexts.saleCash));
    await tester.pumpAndSettle();
    isChoice(bool checked) => isSemantics(isInMutuallyExclusiveGroup: true, hasCheckedState: true, isChecked: checked);
    expect(tester.getSemantics(find.text(AppTexts.saleCash)), isChoice(true));
    expect(tester.getSemantics(find.text(AppTexts.saleCard)), isChoice(false));
  });

  testWidgets('la case « Imprimer le ticket » est mémorisée', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.text(AppTexts.saleTicketPrint));
    await tester.pump();

    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    verify(() => ticketSettings.setPrintAfterSale(true)).called(1);
  });

  testWidgets('plusieurs modes : la vente part avec un paiement par mode', (tester) async {
    registerFallbackValue(const LoadSalesRequested());
    await pumpPanel(tester);

    await tester.tap(find.text(AppTexts.saleSplitPayment));
    await tester.pump();
    await tester.pump();
    await tester.enterText(find.descendant(of: find.byType(SalePaymentLine), matching: find.byType(TextField)), '3000');
    await tester.pump();
    await tester.tap(find.text(AppTexts.saleSplitAdd));
    await tester.pump();
    await tester.tap(find.text(AppTexts.saleConfirm));
    await tester.pump();

    final event = verify(() => saleBloc.add(captureAny())).captured.single as CreateSaleRequested;
    expect(
      event.sale.payments!.map((p) => (p.paymentMethod, p.amount)),
      [(PaymentMethod.cash, 3000), (PaymentMethod.card, 1500)],
    );
    expect(event.sale.paymentMethod, isNull);
  });

  testWidgets('remise globale : sous-total, remise et total ; la vente porte la remise', (tester) async {
    when(() => cartBloc.state).thenReturn(const CartReady([rice], discount: 500));
    await pumpPanel(tester);

    expect(find.text(AppTexts.saleSubtotal), findsOneWidget);
    expect(find.text('-${Convert.numberToDisplay(500)}'), findsOneWidget);
    expect(find.text(Convert.numberToDisplay(4000)), findsOneWidget);

    await tester.tap(find.text(AppTexts.saleCash));
    await tester.pump();
    await tester.tap(find.text(AppTexts.saleConfirm));
    await tester.pump();

    final event = verify(() => saleBloc.add(captureAny())).captured.single as CreateSaleRequested;
    expect((event.sale.total, event.sale.discount), (4000, 500));
  });

  testWidgets('le bouton Remise met à jour la remise du panier', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.widgetWithText(TextButton, AppTexts.saleGlobalDiscount));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(SaleDiscountDialog), matching: find.byType(TextField)), '300');
    await tester.tap(find.text(AppTexts.confirm));
    await tester.pumpAndSettle();

    verify(() => cartBloc.add(const CartDiscountUpdated(300))).called(1);
  });

  Future<void> createClientFromPicker(WidgetTester tester) async {
    await tester.tap(find.text(AppTexts.saleCredit).first);
    await tester.pump();
    await tester.tap(find.text(AppTexts.clientSelect));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.clientNew));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Awa Diop');
    await tester.tap(find.text(AppTexts.add));
    await tester.pumpAndSettle();
  }

  testWidgets('crédit : un client créé depuis la vente est sélectionné une fois enregistré', (tester) async {
    await pumpPanel(tester);
    await createClientFromPicker(tester);

    final created = verify(() => clientBloc.add(captureAny())).captured.single as CreateClientRequested;
    expect(created.client.name, 'Awa Diop');

    clientStates.add(ClientOperationSuccess());
    await tester.pumpAndSettle();

    verify(() => clientBloc.add(const LoadClientsRequested())).called(1);
    expect(find.text(AppTexts.clientSelect), findsNothing);
    expect(find.text('Awa Diop'), findsOneWidget);
  });

  testWidgets('crédit : échec de la création, aucun client sélectionné', (tester) async {
    await pumpPanel(tester);
    await createClientFromPicker(tester);

    clientStates.add(const ClientFailure('Erreur'));
    await tester.pumpAndSettle();

    expect(find.text('Erreur'), findsOneWidget);
    expect(find.text('Awa Diop'), findsNothing);
  });

  testWidgets('crédit : clients non chargés, message et relance dans la fenêtre de choix', (tester) async {
    when(() => clientBloc.state).thenReturn(const ClientFailure('Panne'));
    await pumpPanel(tester);
    await tester.tap(find.text(AppTexts.saleCredit));
    await tester.pump();
    await tester.tap(find.text(AppTexts.clientSelect));
    await tester.pumpAndSettle();

    expect(find.text('Panne'), findsOneWidget);
    clearInteractions(clientBloc);
    await tester.tap(find.text(AppTexts.retry));
    verify(() => clientBloc.add(const LoadClientsRequested())).called(1);
  });

  testWidgets('le dernier mode de paiement est conservé pour la vente suivante', (tester) async {
    final saleStates = StreamController<SaleState>.broadcast();
    addTearDown(saleStates.close);
    whenListen(saleBloc, saleStates.stream, initialState: SaleInitial());
    await pumpPanel(tester);

    await tester.tap(find.text(AppTexts.saleCash));
    await tester.pump();
    await tester.tap(find.text(AppTexts.saleConfirm));
    saleStates.add(const SaleCreated(SaleType.sale));
    await tester.pump();

    final confirm = tester.widget<FilledButton>(find.widgetWithText(FilledButton, AppTexts.saleConfirm));
    expect(confirm.onPressed, isNotNull);
  });

  testWidgets('F12 valide la vente quand elle est prête', (tester) async {
    await pumpPanel(tester);
    await tester.tap(find.text(AppTexts.saleCash));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.f12);
    await tester.pump();

    verify(() => saleBloc.add(any(that: isA<CreateSaleRequested>()))).called(1);
  });

  group('F1 à F5', () {
    PaymentMethod? chosen(WidgetTester tester) => PaymentMethod.values
        .where((m) => tester
            .widget<AppPressable>(find.ancestor(of: find.text(m.label), matching: find.byType(AppPressable)).first)
            .chosen!)
        .firstOrNull;

    testWidgets('choisissent le mode affiché sur le bouton, sans valider', (tester) async {
      await pumpPanel(tester);
      const keys = [
        LogicalKeyboardKey.f1,
        LogicalKeyboardKey.f2,
        LogicalKeyboardKey.f3,
        LogicalKeyboardKey.f4,
        LogicalKeyboardKey.f5,
      ];
      for (final (i, method) in PaymentMethod.values.indexed) {
        await tester.sendKeyEvent(keys[i]);
        await tester.pumpAndSettle();
        expect(chosen(tester), method);
        final button = find.ancestor(of: find.text(method.label), matching: find.byType(AppPressable)).first;
        expect(find.descendant(of: button, matching: find.text('F${i + 1}')), findsOneWidget);
      }
      verifyNever(() => saleBloc.add(any(that: isA<CreateSaleRequested>())));

      await tester.sendKeyEvent(LogicalKeyboardKey.f12);
      final event = verify(() => saleBloc.add(captureAny(that: isA<CreateSaleRequested>()))).captured.single;
      expect((event as CreateSaleRequested).sale.paymentMethod, PaymentMethod.wave);
    });

    testWidgets('Alt+F4 ne choisit rien', (tester) async {
      await pumpPanel(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f4);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(chosen(tester), isNull);
    });

    testWidgets('sans effet si une fenêtre est ouverte', (tester) async {
      await pumpPanel(tester);
      await tester.tap(find.byTooltip(AppTexts.saleCartClear));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.tap(find.text(AppTexts.cancel));
      await tester.pumpAndSettle();
      expect(chosen(tester), isNull);
    });

    testWidgets('sans effet en crédit et en plusieurs modes', (tester) async {
      await pumpPanel(tester);
      await tester.tap(find.text(AppTexts.saleSplitPayment));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.tap(find.text(AppTexts.saleSinglePayment));
      await tester.pumpAndSettle();
      // « Un seul mode » repart sans choix ; en crédit, F1 ne prépare pas non plus de mode.
      expect(chosen(tester), isNull);
      await tester.tap(find.text(AppTexts.saleCredit).first);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.pumpAndSettle();
      expect(find.text(AppTexts.saleMissingClient), findsOneWidget);
      expect(find.text(AppTexts.salePaymentKey(1)), findsNothing);
    });
  });

  testWidgets('F12 sans mode de paiement : rien ne se passe', (tester) async {
    await pumpPanel(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.f12);
    await tester.pump();

    verifyNever(() => saleBloc.add(any(that: isA<CreateSaleRequested>())));
  });

  testWidgets('remboursement : F12 demande confirmation, rien ne part avant ; confirmer rembourse', (tester) async {
    await pumpPanel(tester);
    await tester.tap(find.text(AppTexts.saleRefund));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.f12);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    verifyNever(() => saleBloc.add(any(that: isA<CreateSaleRequested>())));

    // Titre et bouton disent « Rembourser » : on vise le bouton de confirmation.
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, AppTexts.saleConfirmRefund)),
    );
    await tester.pumpAndSettle();
    verify(
      () => saleBloc.add(
        any(that: isA<CreateSaleRequested>().having((e) => e.sale.type, 'type', SaleType.refund)),
      ),
    ).called(1);
  });

  testWidgets('le total à payer domine : au moins 28 px sur un écran de 900 px de haut', (tester) async {
    await pumpPanel(tester);
    final total = tester.widget<Text>(find.byKey(const Key('sale-total')));
    expect(total.style!.fontSize, greaterThanOrEqualTo(28));
  });

  testWidgets('écran minimal 1366 × 720 : le panneau du panier ne déborde pas', (tester) async {
    await pumpPanel(tester);
    // Le panneau occupe 9/20 de la largeur de la caisse, barre latérale de 224 px retirée.
    tester.view.physicalSize = const Size((1366 - 224) * 9 / 20, 720);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('sale-total')), findsOneWidget);
  });

  testWidgets('le raccourci F12 est écrit sur le bouton Valider', (tester) async {
    await pumpPanel(tester);
    expect(find.text(AppTexts.saleConfirmKey), findsOneWidget);
  });

  testWidgets('Valider grisé : la raison est affichée, et disparaît une fois le mode choisi', (tester) async {
    await pumpPanel(tester);
    expect(find.text(AppTexts.saleMissingMethod), findsOneWidget);

    await tester.tap(find.text(PaymentMethod.cash.label));
    await tester.pump();
    expect(find.byKey(const Key('sale-missing-reason')), findsNothing);
  });
}
