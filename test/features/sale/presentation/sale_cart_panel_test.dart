import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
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

void main() {
  late _MockCartBloc cartBloc;
  late _MockSaleBloc saleBloc;
  late _MockProductBloc productBloc;
  late _MockTicketSettings ticketSettings;

  const rice = SaleItem(id: '', saleId: '', productId: 'p1', productName: 'Riz 5 kg', quantity: 1, unitPrice: 4500);

  setUp(() {
    cartBloc = _MockCartBloc();
    saleBloc = _MockSaleBloc();
    productBloc = _MockProductBloc();
    when(() => cartBloc.state).thenReturn(const CartReady([rice]));
    when(() => saleBloc.state).thenReturn(SaleInitial());
    when(() => productBloc.state).thenReturn(ProductInitial());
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
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<CartBloc>.value(value: cartBloc),
              BlocProvider<SaleBloc>.value(value: saleBloc),
              BlocProvider<ProductBloc>.value(value: productBloc),
            ],
            child: const SaleCartPanel(),
          ),
        ),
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
}
