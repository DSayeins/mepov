import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/features/sale/home/controller/sale_controller.dart';

part 'sale_event.dart';
part 'sale_state.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final SaleController _controller;
  List<CartData> carts = [];
  int amount = 0;

  SaleBloc(this._controller) : super(SaleInitial()) {
    on<SaleCalculate>(_onCalculate);
    on<SaleStoreTransaction>(_onStoreTransaction);
    on<SaleStoreCredit>(_onStoreCredit);
  }

  Future<void> _onCalculate(SaleCalculate event, Emitter emit) async {
    try {
      emit(SaleProcess());
      amount = 0;
      carts = event.carts;

      for (var cart in carts) {
        amount += (cart.price * cart.quantity);
      }

      emit(SaleUpdated(amount));
    } on CustomException catch (e) {
      emit(SaleFail(e.message));
    }
  }

  Future<void> _onStoreTransaction(
      SaleStoreTransaction event, Emitter emit) async {
    try {
      final data = event.data;

      emit(SaleProcess());

      if (data['description'] == 'vente') {
        await _controller.storeSale(carts, event.data);
      } else {
        await _controller.storeRefund(carts, data);
      }
      emit(SaleSuccess());
    } on CustomException catch (e) {
      emit(SaleFail(e.message));
    }
  }

  Future<void> _onStoreCredit(SaleStoreCredit event, Emitter emit) async {
    try {
      emit(SaleProcess());
      print('credit bloc');
      await _controller.storeCredit(carts, event.data);
      emit(SaleSuccess());
    } on CustomException catch (e) {
      emit(SaleFail(e.message));
    }
  }
}
