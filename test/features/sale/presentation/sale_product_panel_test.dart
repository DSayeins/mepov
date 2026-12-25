import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_product_panel.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockCartBloc extends MockBloc<CartEvent, CartState> implements CartBloc {}

void main() {
  setUpAll(() => registerFallbackValue(const CartLoaded()));

  final outOfStock = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 0, createdAt: DateTime(2026, 10));
  final oil = Product(
    id: 'p2', name: 'Huile 1 L', price: 1200, quantity: 10, barcode: '3017620422003', createdAt: DateTime(2026, 10),
  );
  const oilInCart = SaleItem(id: '', saleId: '', productId: 'p2', productName: 'Huile 1 L', quantity: 1, unitPrice: 1200);

  late _MockCartBloc cartBloc;

  Future<void> pumpPanel(
    WidgetTester tester, {
    required bool refund,
    List<Product>? products,
    List<SaleItem> cart = const [],
  }) async {
    final productBloc = _MockProductBloc();
    cartBloc = _MockCartBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded(products ?? [outOfStock]));
    when(() => cartBloc.state).thenReturn(CartReady(cart));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<ProductBloc>.value(value: productBloc),
              BlocProvider<CartBloc>.value(value: cartBloc),
            ],
            child: SaleProductPanel(refund: refund),
          ),
        ),
      ),
    );
  }

  testWidgets("titre de panneau « Articles » (h3), pas le titre de l'écran Articles", (tester) async {
    await pumpPanel(tester, refund: false);
    expect(find.text(AppTexts.productTitle), findsNothing);
    final title = tester.widget<Text>(find.text(AppTexts.saleProductsTitle));
    expect(title.style?.fontSize, 16);
  });

  testWidgets('vente : un article sans stock ne peut pas être ajouté', (tester) async {
    await pumpPanel(tester, refund: false);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
  });

  testWidgets('remboursement : un article sans stock peut être ajouté', (tester) async {
    await pumpPanel(tester, refund: true);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
  });

  Future<void> scan(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
  }

  testWidgets('la recherche porte aussi sur le code-barres', (tester) async {
    await pumpPanel(tester, refund: false, products: [outOfStock, oil]);

    await tester.enterText(find.byType(TextField), '30176');
    await tester.pump();

    expect(find.text('Huile 1 L'), findsOneWidget);
    expect(find.text('Riz 5 kg'), findsNothing);
  });

  testWidgets("Entrée sur un code-barres ajoute l'article et vide la recherche", (tester) async {
    await pumpPanel(tester, refund: false, products: [outOfStock, oil]);

    await scan(tester, '3017620422003');

    final added = verify(() => cartBloc.add(captureAny())).captured.single as AddToCartRequested;
    expect(added.dto.productId, 'p2');
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('un article déjà au panier voit sa quantité augmenter', (tester) async {
    await pumpPanel(tester, refund: false, products: [oil], cart: [oilInCart]);

    await scan(tester, '3017620422003');

    verify(() => cartBloc.add(const CartQuantityUpdated(productId: 'p2', quantity: 2))).called(1);
  });

  testWidgets("code inconnu : message, rien n'est ajouté", (tester) async {
    await pumpPanel(tester, refund: false, products: [oil]);

    await scan(tester, '999');

    expect(find.text(AppTexts.saleScanNotFound), findsOneWidget);
    verifyNever(() => cartBloc.add(any()));
  });

  testWidgets("vente : un article sans stock scanné n'est pas ajouté", (tester) async {
    await pumpPanel(tester, refund: false, products: [outOfStock.copyWith(barcode: '111')]);

    await scan(tester, '111');

    expect(find.text(AppTexts.saleOutOfStock), findsOneWidget);
    verifyNever(() => cartBloc.add(any()));
  });

  testWidgets('article déjà au panier : le bouton reste et augmente la quantité', (tester) async {
    await pumpPanel(tester, refund: false, products: [oil], cart: [oilInCart]);

    await tester.tap(find.byIcon(Icons.add_rounded));

    verify(() => cartBloc.add(const CartQuantityUpdated(productId: 'p2', quantity: 2))).called(1);
  });

  testWidgets("un clic sur la ligne ajoute l'article", (tester) async {
    await pumpPanel(tester, refund: false, products: [oil]);

    await tester.tap(find.text('Huile 1 L'));

    final added = verify(() => cartBloc.add(captureAny())).captured.single as AddToCartRequested;
    expect(added.dto.productId, 'p2');
  });

  group('quantité rapide « 3* »', () {
    String search(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

    testWidgets('3*code : ajoute 3 unités et vide la recherche', (tester) async {
      await pumpPanel(tester, refund: false, products: [outOfStock, oil]);
      await scan(tester, '3*3017620422003');

      final added = verify(() => cartBloc.add(captureAny())).captured.single as AddToCartRequested;
      expect((added.dto.productId, added.dto.quantity), ('p2', 3));
      expect(search(tester), isEmpty);
    });

    testWidgets("s'ajoute à la quantité du panier", (tester) async {
      await pumpPanel(tester, refund: false, products: [oil], cart: [oilInCart]);
      await scan(tester, '3*huile');
      verify(() => cartBloc.add(const CartQuantityUpdated(productId: 'p2', quantity: 4))).called(1);
    });

    testWidgets('stock dépassé : message, rien ajouté, saisie gardée', (tester) async {
      await pumpPanel(tester, refund: false, products: [oil], cart: [oilInCart]);
      await scan(tester, '10*huile');
      expect(find.text(AppTexts.saleOutOfStock), findsOneWidget);
      expect(search(tester), '10*huile');
      verifyNever(() => cartBloc.add(any()));
    });

    testWidgets('la liste reste filtrée ; un clic ajoute 3 puis vide la recherche', (tester) async {
      await pumpPanel(tester, refund: false, products: [outOfStock, oil]);
      await tester.enterText(find.byType(TextField), '3*hui');
      await tester.pump();
      expect(find.text('Riz 5 kg'), findsNothing);

      await tester.tap(find.text('Huile 1 L'));
      await tester.pump();
      final added = verify(() => cartBloc.add(captureAny())).captured.single as AddToCartRequested;
      expect(added.dto.quantity, 3);
      expect(search(tester), isEmpty);
      expect(find.text('Riz 5 kg'), findsOneWidget);
    });

    testWidgets("« 3* » seul, « 0* » ou un code-barres devant « * » : rien n'est ajouté", (tester) async {
      await pumpPanel(tester, refund: true, products: [oil]);
      for (final text in ['3*', '0*huile', '3017620422003*huile']) {
        await scan(tester, text);
      }
      verifyNever(() => cartBloc.add(any()));
    });
  });

  testWidgets('clic sur un article (ligne ou « + ») : le focus revient dans la recherche, scan suivant saisi', (
    tester,
  ) async {
    await pumpPanel(tester, refund: false, products: [oil]);
    final focus = tester.widget<EditableText>(find.byType(EditableText)).focusNode;
    for (final target in [find.text('Huile 1 L'), find.byIcon(Icons.add_rounded)]) {
      await tester.enterText(find.byType(TextField), 'hui');
      await tester.pump();
      await tester.tap(target, kind: PointerDeviceKind.mouse);
      await tester.pump();
      verify(() => cartBloc.add(any())).called(1);
      expect(focus.hasFocus, isTrue);
      // Texte sélectionné : le code scanné le remplace au lieu de s'y ajouter.
      final value = tester.widget<TextField>(find.byType(TextField)).controller!.value;
      expect(value.selection.textInside(value.text), 'hui');
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('la croix (bouton « Effacer la recherche ») vide la recherche', (tester) async {
    await pumpPanel(tester, refund: false, products: [oil]);
    await tester.enterText(find.byType(TextField), 'huile');
    await tester.pump();

    await tester.tap(find.byTooltip(AppTexts.searchClear));
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('Échap vide la recherche, le focus reste dans le champ', (tester) async {
    await pumpPanel(tester, refund: false, products: [oil]);
    await tester.enterText(find.byType(TextField), 'huile');
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
  });

  testWidgets('bouton « + » : info-bulle et focus clavier, Entrée ajoute', (tester) async {
    await pumpPanel(tester, refund: false, products: [oil]);
    expect(find.byTooltip(AppTexts.saleAddProduct), findsOneWidget);

    // Focus placé sur le bouton (comme par Tab), puis Entrée.
    final focus = Focus.of(tester.element(find.byIcon(Icons.add_rounded)));
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(focus.hasFocus, isTrue, reason: 'le focus reste sur le bouton');

    final added = verify(() => cartBloc.add(captureAny())).captured.single as AddToCartRequested;
    expect(added.dto.productId, 'p2');
  });
}
