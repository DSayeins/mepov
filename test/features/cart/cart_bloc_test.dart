import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/cart/data/datasource/cart_local_datasource.dart';
import 'package:mepov/features/cart/data/repository/cart_repository_impl.dart';
import 'package:mepov/features/cart/domain/usecases/add_to_cart.dart';
import 'package:mepov/features/cart/domain/usecases/clear_cart.dart';
import 'package:mepov/features/cart/domain/usecases/get_cart_discount.dart';
import 'package:mepov/features/cart/domain/usecases/get_cart_items.dart';
import 'package:mepov/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_discount.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_reduction.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/promotion/domain/usecases/get_active_promotion_for_product.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_helper.dart';

class _MockPromotion extends Mock implements GetActivePromotionForProduct {}

/// Envoie [event] puis attend l'état final : un délai fixe ne suffit pas quand
/// SQLite FFI répond lentement (suite complète en parallèle).
Future<void> _addAndSettle(CartBloc bloc, CartEvent event) {
  bloc.add(event);
  return bloc.stream.firstWhere((state) => state is CartReady || state is CartFailure);
}

void main() {
  setUpAll(initSqliteFfi);

  const rice = SaleItem(id: '', saleId: '', productId: 'p1', productName: 'Riz', quantity: 2, unitPrice: 4500);

  late Directory dir;
  late Database db;
  late CartRepositoryImpl repository;
  late _MockPromotion promotion;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    repository = CartRepositoryImpl(CartLocalDatasource(db));
    promotion = _MockPromotion();
    when(() => promotion(any())).thenAnswer((_) async => const Right(null));
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  CartBloc buildBloc() => CartBloc(
    getCartItems: GetCartItems(repository),
    addToCart: AddToCart(repository),
    removeFromCart: RemoveFromCart(repository),
    updateCartQuantity: UpdateCartQuantity(repository),
    updateCartReduction: UpdateCartReduction(repository),
    clearCart: ClearCart(repository),
    getCartDiscount: GetCartDiscount(repository),
    updateCartDiscount: UpdateCartDiscount(repository),
    getActivePromotion: promotion,
  );

  test('la remise globale est déduite du sous-total, sans le dépasser', () {
    expect((const CartReady([rice], discount: 1000)).total, 8000);
    expect((const CartReady([rice], discount: 1000)).subtotal, 9000);
    expect((const CartReady([rice], discount: 20000)).effectiveDiscount, 9000);
    expect((const CartReady([rice], discount: 20000)).total, 0);
  });

  blocTest<CartBloc, CartState>(
    'un panier enregistré est retrouvé au chargement, remise comprise',
    setUp: () async {
      await repository.addItem(rice);
      await repository.updateDiscount(1000);
    },
    build: buildBloc,
    act: (bloc) => _addAndSettle(bloc, const CartLoaded()),
    expect: () => [CartLoading(), const CartReady([rice], discount: 1000)],
  );

  blocTest<CartBloc, CartState>(
    'la remise globale est enregistrée',
    setUp: () => repository.addItem(rice),
    build: buildBloc,
    act: (bloc) => _addAndSettle(bloc, const CartDiscountUpdated(500)),
    expect: () => [CartLoading(), const CartReady([rice], discount: 500)],
    verify: (_) async => expect((await repository.getDiscount()).getOrElse(() => -1), 500),
  );

  blocTest<CartBloc, CartState>(
    'vider le panier efface les articles et la remise',
    setUp: () async {
      await repository.addItem(rice);
      await repository.updateDiscount(1000);
    },
    build: buildBloc,
    act: (bloc) => _addAndSettle(bloc, const CartCleared()),
    expect: () => [const CartReady([])],
    verify: (_) async => expect((await repository.getDiscount()).getOrElse(() => -1), 0),
  );
}
