import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/sale/cart/domain/usecases/cart_get_all_by_payment.dart';
import 'package:meta/meta.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartGetAllByPayment _getAllByPayment;

  List<Cart> carts = [];
  List<Cart> cartListForHistory = [];

  CartBloc(getAllByPayment)
      : _getAllByPayment = getAllByPayment,
        super(CartInitial()) {
    on<CartAddItemEvent>((event, emit) {
      if (carts.contains(event.cart)) {
        carts = carts.map<Cart>((cart) {
          if (cart.productId == event.cart.productId) {
            final quantity = (cart.quantity + event.cart.quantity);

            return cart.copyWith(
              quantity: quantity,
              total: cart.total + event.cart.total,
            );
          }
          return cart;
        }).toList();
      } else {
        carts.add(event.cart);
      }
      emit(CartUpdated(carts));
    });

    on<CartEmptyEvent>((event, emit) {
      carts = [];
      emit(CartUpdated(carts));
    });

    on<CartRemoveEvent>((event, emit) {
      carts = carts.where((cart) => cart.productId != event.id).toList();
      emit(CartUpdated(carts));
    });

    on<CartUpdateEvent>((event, emit) async {
      carts = carts.map<Cart>((cart) {
        if (cart.productId == event.cart.productId) {
          return event.cart;
        }

        return cart;
      }).toList();

      emit(CartUpdated(carts));
    });

    on<CartGetAllByPaymentEvent>((event, emit) async {
      try {
        emit(CartLoaded());
        cartListForHistory = await _getAllByPayment(event.paymentID);
        int total = 0;

        for (var cart in cartListForHistory) {
          total += cart.total;
        }

        emit(CartListFetched(cartListForHistory, total));
      } on CustomException catch (e) {
        emit(CartError(e.message));
      }
    });
  }
}
