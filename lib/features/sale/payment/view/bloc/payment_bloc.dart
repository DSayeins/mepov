import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/sale/payment/controller/payment_controller.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  int amount = 0;
  List<CartData> carts = [];

  final PaymentController _controller;

  PaymentBloc(this._controller) : super(PaymentInitial()) {
    on<PaymentCalculate>(_onCalculate);

    on<PaymentStore>(_onPaymentStore);

    on<PaymentFetchAll>((event, emit) async {
      try {
        emit(PaymentLoad());
        final payments =
            await _controller.getAllByCashRegister(event.cashRegisterID);
        emit(PaymentProvideData(payments));
      } on CustomException catch (e) {
        emit(PaymentFail(e.message));
      }
    });
  }

  Future<void> _onCalculate(PaymentCalculate event, Emitter emit) async {
    try {
      emit(PaymentProcess());
      int amount = 0;
      carts = event.carts;

      for (var cart in carts) {
        amount += (cart.price * cart.quantity);
      }

      emit(PaymentUpdated(amount));
    } on CustomException catch (e) {
      emit(PaymentFail(e.message));
    }
  }

  Future<void> _onPaymentStore(PaymentStore event, Emitter emit) async {
    try {
      emit(PaymentProcess());
      await _controller.store(carts, event.data);
      emit(PaymentSuccess());
    } on CustomException catch (e) {
      emit(PaymentFail(e.message));
    }
  }
}
