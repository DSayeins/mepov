import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_item.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  List<CartData> carts = [];

  CartBloc() : super(CartInitial()) {
    on<CartAdd>(_onAdd);
    on<CartEmpty>(_onEmpty);
    on<CartUpdate>(_onUpdate);
    on<CartDelete>(_onDelete);
  }

  Future<void> _onAdd(CartAdd event, Emitter emit) async {
    try {
      emit(CartProcess());

      if (carts.isEmpty) {
        carts.add(event.cart);
      } else {
        if (!carts.contains(event.cart)) {
          if (event.cart.quantity > event.stockQuantity) {
            emit(
              CartFail(
                  "La quantité saisie est supérieur à la quantité du stock."),
            );
          }

          carts.add(event.cart);
        } else {
          emit(CartFail("Ce produit est deja present dans le panier."));
        }
      }

      emit(CartProvideData(carts));
    } on CustomException catch (e) {
      emit(CartFail(e.message));
    }
  }

  Future<void> _onEmpty(CartEmpty event, Emitter emit) async {
    try {
      emit(CartProcess());

      carts = [];

      emit(CartProvideData(carts));
    } on CustomException catch (e) {
      emit(CartFail(e.message));
    }
  }

  Future<void> _onUpdate(CartUpdate event, Emitter emit) async {
    try {
      emit(CartProcess());

      carts = carts.map((cart) {
        if (cart == event.cart) {
          return event.cart;
        }

        return cart;
      }).toList();

      emit(CartProvideData(carts));
    } on CustomException catch (e) {
      emit(CartFail(e.message));
    }
  }

  Future<void> _onDelete(CartDelete event, Emitter emit) async {
    try {
      emit(CartProcess());

      carts = carts.where((cart) => cart != event.cart).toList();

      emit(CartProvideData(carts));
    } on CustomException catch (e) {
      emit(CartFail(e.message));
    }
  }
}
