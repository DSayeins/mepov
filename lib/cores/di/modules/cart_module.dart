import 'package:get_it/get_it.dart';
import 'package:mepov/features/cart/data/repository/cart_repository_impl.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';
import 'package:mepov/features/cart/domain/usecases/add_to_cart.dart';
import 'package:mepov/features/cart/domain/usecases/clear_cart.dart';
import 'package:mepov/features/cart/domain/usecases/get_cart_items.dart';
import 'package:mepov/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_reduction.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/promotion/domain/usecases/get_active_promotion_for_product.dart';

void registerCart(GetIt sl) {
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl());

  sl.registerLazySingleton(() => GetCartItems(sl()));
  sl.registerLazySingleton(() => AddToCart(sl()));
  sl.registerLazySingleton(() => RemoveFromCart(sl()));
  sl.registerLazySingleton(() => UpdateCartQuantity(sl()));
  sl.registerLazySingleton(() => UpdateCartReduction(sl()));
  sl.registerLazySingleton(() => ClearCart(sl()));

  sl.registerLazySingleton(
    () => CartBloc(
      getCartItems:        sl(),
      addToCart:           sl(),
      removeFromCart:      sl(),
      updateCartQuantity:  sl(),
      updateCartReduction: sl(),
      clearCart:           sl(),
      getActivePromotion:  sl<GetActivePromotionForProduct>(),
    ),
  );
}
