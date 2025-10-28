import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_get_all.dart';
import 'package:meta/meta.dart';

part 'sale_event.dart';
part 'sale_state.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  List<Stock> stocks = [];
  List<Cart> carts = [];

  final StockGetAll _getAll;

  SaleBloc(fetchList)
      : _getAll = fetchList,
        super(SaleCartInitial()) {
    on<SaleDisplayListEvent>(_onSaleFetchList);

    on<SaleAddStockToCartEvent>(_onSaleAddStockToCart);

    on<SaleEmptyEvent>(_onEmptySale);

    on<SaleSearchEvent>((event, emit) {
      List<Stock> search = [];

      if (!event.isCode) {
        search = stocks.where((stock) => stock.name!.toLowerCase().contains(event.value.toLowerCase())).toList();
      } else {
        search = stocks.where((stock) => event.isCode && stock.code == event.value).toList();
      }

      emit(SaleSearchState(search));
    });

    on<SaleInitEvent>(
      (event, emit) async {
        try {
          stocks = await _getAll();
          emit(SaleFetchList(stocks: stocks));
        } on CustomException catch (e) {
          emit(SaleError(message: e.message));
        }
      },
    );

    on<SaleEmptyCartEvent>(
      (event, emit) async {
        carts = [];
        emit(SaleCartUpdated(carts));
      },
    );

    on<SaleCartAddItemEvent>(
      (event, emit) async {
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

        final clone = carts;

        emit(SaleCartUpdated(clone));
      },
    );
  }

  Future<void> _onSaleFetchList(SaleDisplayListEvent event, Emitter emit) async {
    try {
      emit(SaleLoad());
      stocks = await _getAll();
      emit(SaleFetchList(stocks: stocks));
    } on CustomException catch (e) {
      emit(SaleError(message: e.message));
    }
  }

  Future<void> _onSaleAddStockToCart(
    SaleAddStockToCartEvent event,
    Emitter emit,
  ) async {
    stocks.add(event.stock);
    emit(SaleAddedStockToCart(stocks: stocks));
  }

  Future<void> _onEmptySale(SaleEmptyEvent event, Emitter emit) async {
    stocks = [];
    emit(SaleAddedStockToCart(stocks: stocks));
  }
}
