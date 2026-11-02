import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/domain/usecases/add_to_cart.dart';
import 'package:mepov/features/cart/domain/usecases/clear_cart.dart';
import 'package:mepov/features/cart/domain/usecases/get_cart_discount.dart';
import 'package:mepov/features/cart/domain/usecases/get_cart_items.dart';
import 'package:mepov/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_discount.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_quantity.dart';
import 'package:mepov/features/cart/domain/usecases/update_cart_reduction.dart';
import 'package:mepov/features/promotion/domain/usecases/get_active_promotion_for_product.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({
    required GetCartItems getCartItems,
    required AddToCart addToCart,
    required RemoveFromCart removeFromCart,
    required UpdateCartQuantity updateCartQuantity,
    required UpdateCartReduction updateCartReduction,
    required ClearCart clearCart,
    required GetCartDiscount getCartDiscount,
    required UpdateCartDiscount updateCartDiscount,
    required GetActivePromotionForProduct getActivePromotion,
  }) : _getCartItems = getCartItems,
       _addToCart = addToCart,
       _removeFromCart = removeFromCart,
       _updateCartQuantity = updateCartQuantity,
       _updateCartReduction = updateCartReduction,
       _clearCart = clearCart,
       _getCartDiscount = getCartDiscount,
       _updateCartDiscount = updateCartDiscount,
       _getActivePromotion = getActivePromotion,
       super(CartInitial()) {
    on<CartLoaded>(_onLoad);
    on<AddToCartRequested>(_onAdd);
    on<RemoveFromCartRequested>(_onRemove);
    on<CartQuantityUpdated>(_onQuantityUpdated);
    on<CartReductionUpdated>(_onReductionUpdated);
    on<CartDiscountUpdated>(_onDiscountUpdated);
    on<CartCleared>(_onClear);
  }

  final GetCartItems _getCartItems;
  final AddToCart _addToCart;
  final RemoveFromCart _removeFromCart;
  final UpdateCartQuantity _updateCartQuantity;
  final UpdateCartReduction _updateCartReduction;
  final ClearCart _clearCart;
  final GetCartDiscount _getCartDiscount;
  final UpdateCartDiscount _updateCartDiscount;
  final GetActivePromotionForProduct _getActivePromotion;

  Future<void> _onLoad(CartLoaded event, Emitter<CartState> emit) async {
    emit(CartLoading());
    final result = await _getCartItems();
    final discount = await _getCartDiscount();
    result.fold(
      (failure) => emit(CartFailure(failure.message)),
      (items) => emit(CartReady(items, discount: discount.getOrElse(() => 0))),
    );
  }

  Future<void> _onAdd(AddToCartRequested event, Emitter<CartState> emit) async {
    var dto = event.dto;
    final promoResult = await _getActivePromotion(dto.productId);
    promoResult.fold(
      (_) {},
      (promotion) {
        if (promotion != null) {
          final reduction = promotion.discountAmount(dto.unitPrice) * dto.quantity;
          dto = dto.copyWith(reduction: reduction, hasPromotion: true);
        }
      },
    );
    final result = await _addToCart(dto);
    result.fold((failure) => emit(CartFailure(failure.message)), (_) => add(const CartLoaded()));
  }

  Future<void> _onRemove(RemoveFromCartRequested event, Emitter<CartState> emit) async {
    final result = await _removeFromCart(event.productId);
    result.fold((failure) => emit(CartFailure(failure.message)), (_) => add(const CartLoaded()));
  }

  Future<void> _onQuantityUpdated(CartQuantityUpdated event, Emitter<CartState> emit) async {
    final result = await _updateCartQuantity(event.productId, event.quantity);
    result.fold((failure) => emit(CartFailure(failure.message)), (_) => add(const CartLoaded()));
  }

  Future<void> _onReductionUpdated(CartReductionUpdated event, Emitter<CartState> emit) async {
    final result = await _updateCartReduction(event.productId, event.reduction);
    result.fold((failure) => emit(CartFailure(failure.message)), (_) => add(const CartLoaded()));
  }

  Future<void> _onDiscountUpdated(CartDiscountUpdated event, Emitter<CartState> emit) async {
    final result = await _updateCartDiscount(event.discount < 0 ? 0 : event.discount);
    result.fold((failure) => emit(CartFailure(failure.message)), (_) => add(const CartLoaded()));
  }

  Future<void> _onClear(CartCleared event, Emitter<CartState> emit) async {
    final result = await _clearCart();
    result.fold((failure) => emit(CartFailure(failure.message)), (_) => emit(CartReady(const [])));
  }
}
