import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/features/sale/cart/controller/cart_controller.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartController _controller;

  List<CartData> carts = [];

  CartBloc(this._controller) : super(CartInitial()) {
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
          carts.add(event.cart);
        } else {
          carts = carts.map((cart) {
            if (cart == event.cart) {
              return cart.copyWith(
                  quantity: cart.quantity + event.cart.quantity);
            }

            return cart;
          }).toList();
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
