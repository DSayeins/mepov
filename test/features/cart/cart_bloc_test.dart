import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';
import 'package:mepov/features/cart/domain/usecases/add_to_cart.dart';
import 'package:mepov/features/cart/domain/usecases/clear_cart.dart';
import 'package:mepov/features/cart/domain/usecases/get_cart_items.dart';
import 'package:mepov/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_reduction.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';
import 'package:mepov/features/promotion/domain/usecases/get_active_promotion_for_product.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetItems extends Mock implements GetCartItems {}

class _MockClear extends Mock implements ClearCart {}

void main() {
  const rice = SaleItem(id: '', saleId: '', productId: 'p1', productName: 'Riz', quantity: 2, unitPrice: 4500);

  late _MockGetItems getItems;
  late _MockClear clear;

  setUp(() {
    getItems = _MockGetItems();
    clear = _MockClear();
    when(() => getItems()).thenAnswer((_) async => const Right([rice]));
    when(() => clear()).thenAnswer((_) async => const Right(unit));
  });

  CartBloc buildBloc() => CartBloc(
    getCartItems: getItems,
    addToCart: AddToCart(_NoRepository()),
    removeFromCart: RemoveFromCart(_NoRepository()),
    updateCartQuantity: UpdateCartQuantity(_NoRepository()),
    updateCartReduction: UpdateCartReduction(_NoRepository()),
    clearCart: clear,
    getActivePromotion: GetActivePromotionForProduct(_NoPromotionRepository()),
  );

  test('la remise globale est déduite du sous-total, sans le dépasser', () {
    expect((const CartReady([rice], discount: 1000)).total, 8000);
    expect((const CartReady([rice], discount: 1000)).subtotal, 9000);
    expect((const CartReady([rice], discount: 20000)).effectiveDiscount, 9000);
    expect((const CartReady([rice], discount: 20000)).total, 0);
  });

  blocTest<CartBloc, CartState>(
    'la remise globale est conservée quand le panier est rechargé',
    build: buildBloc,
    act: (bloc) => bloc
      ..add(const CartDiscountUpdated(1000))
      ..add(const CartLoaded()),
    expect: () => [CartLoading(), const CartReady([rice], discount: 1000)],
  );

  blocTest<CartBloc, CartState>(
    'vider le panier remet la remise à zéro',
    build: buildBloc,
    act: (bloc) => bloc
      ..add(const CartDiscountUpdated(1000))
      ..add(const CartCleared()),
    expect: () => [const CartReady([])],
  );
}

class _NoRepository extends Mock implements CartRepository {}

class _NoPromotionRepository extends Mock implements PromotionRepository {}
