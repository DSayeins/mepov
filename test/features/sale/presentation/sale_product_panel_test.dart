import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_product_panel.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockCartBloc extends MockBloc<CartEvent, CartState> implements CartBloc {}

void main() {
  final outOfStock = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 0, createdAt: DateTime(2026, 10));

  Future<void> pumpPanel(WidgetTester tester, {required bool refund}) async {
    final productBloc = _MockProductBloc();
    final cartBloc = _MockCartBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([outOfStock]));
    when(() => cartBloc.state).thenReturn(const CartReady([]));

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

  testWidgets('vente : un article sans stock ne peut pas être ajouté', (tester) async {
    await pumpPanel(tester, refund: false);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
  });

  testWidgets('remboursement : un article sans stock peut être ajouté', (tester) async {
    await pumpPanel(tester, refund: true);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
  });
}
