import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/models/transaction.dart';
import 'package:mepov/features/sale/transaction/controller/transaction_controller.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  int amount = 0;
  List<CartData> carts = [];

  final TransactionController _controller;

  TransactionBloc(this._controller) : super(TransactionInitial()) {
    on<TransactionCalculate>(_onCalculate);

    on<TransactionRefresh>(_onTransactionRefresh);

    on<TransactionGetAll>(_onGetAll);

    on<TransactionGetCustomers>(_onGetCustomers);
  }

  Future<void> _onCalculate(TransactionCalculate event, Emitter emit) async {}

  Future<void> _onTransactionRefresh(
      TransactionRefresh event, Emitter emit) async {
    try {
      emit(TransactionUpdated(event.amount));
    } on CustomException catch (e) {
      emit(TransactionFail(e.message));
    }
  }

  Future<void> _onGetAll(TransactionGetAll event, Emitter emit) async {
    try {
      emit(TransactionLoad());
      final payments =
          await _controller.getAllByCashRegister(event.cashRegisterID);
      emit(TransactionProvideData(payments));
    } on CustomException catch (e) {
      emit(TransactionFail(e.message));
    }
  }

  Future<void> _onGetCustomers(
      TransactionGetCustomers event, Emitter emit) async {
    try {
      emit(TransactionLoadCustomers());
      final customers = await _controller.getCustomers();
      emit(TransactionProvideCustomers(customers));
    } on CustomException catch (e) {
      emit(TransactionFail(e.message));
    }
  }
}
