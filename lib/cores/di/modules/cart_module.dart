import 'package:get_it/get_it.dart';
import 'package:mepov/features/cart/data/datasource/cart_local_datasource.dart';
import 'package:mepov/features/cart/data/repository/cart_repository_impl.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';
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
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerCart(GetIt sl, Database db) {
  sl.registerLazySingleton<CartLocalDatasource>(() => CartLocalDatasource(db));
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()));

  sl.registerLazySingleton(() => GetCartItems(sl()));
  sl.registerLazySingleton(() => AddToCart(sl()));
  sl.registerLazySingleton(() => RemoveFromCart(sl()));
  sl.registerLazySingleton(() => UpdateCartQuantity(sl()));
  sl.registerLazySingleton(() => UpdateCartReduction(sl()));
  sl.registerLazySingleton(() => ClearCart(sl()));
  sl.registerLazySingleton(() => GetCartDiscount(sl()));
  sl.registerLazySingleton(() => UpdateCartDiscount(sl()));

  sl.registerLazySingleton(
    () => CartBloc(
      getCartItems:        sl(),
      addToCart:           sl(),
      removeFromCart:      sl(),
      updateCartQuantity:  sl(),
      updateCartReduction: sl(),
      clearCart:           sl(),
      getCartDiscount:     sl(),
      updateCartDiscount:  sl(),
      getActivePromotion:  sl<GetActivePromotionForProduct>(),
    ),
  );
}
