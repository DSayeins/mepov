import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/sale/payment/domain/usecases/payment_get_all.dart';
import 'package:mepov/features/sale/payment/domain/usecases/payment_save.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  int amount = 0;
  List<Cart> carts = [];
  

  // final void Function() _notifierCart;
  // final void Function() _notifierStockList;
  // final void Function() _notifierCashRegister;

  PaymentBloc(salePayment, paymentGetAll)
      : _salePayment = salePayment,
        _paymentGetAll = paymentGetAll,
        super(PaymentInitial()) {
    on<PaymentEvent>((event, emit) {});

    on<CalculateAmount>((event, emit) {
      carts = event.carts;
      amount = 0;

      for (var cart in carts) {
        amount += cart.total;
      }

      emit(PaymentUpdated(amount));
    });

    on<SavePayment>((event, emit) async {
      try {
        emit(PaymentProcessing(true));

        if (amount > 0 && carts.isNotEmpty) {
          await _salePayment(carts);

          emit(PaymentUpdated(0));
          emit(PaymentNotifier());

          amount = 0;
          carts = [];
        } else {
          emit(
            PaymentExceptionCatched("Payment impossible, car le montant total est null"),
          );
        }

        emit(PaymentProcessing(false));
      } on CustomException catch (e) {
        emit(PaymentExceptionCatched(e.message));
      }
    });

    on<PaymentFetchAll>((event, emit) async {
      try {
        emit(PaymentLoad());
        final payments = await _paymentGetAll(event.cashRegisterID);
        emit(PaymentDisplayList(payments));
      } on CustomException catch (e) {
        emit(PaymentExceptionCatched(e.message));
      }
    });
  }
}
