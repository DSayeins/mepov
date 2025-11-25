import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/cashier/controller/cashier_controller.dart';

part 'cashier_event.dart';
part 'cashier_state.dart';

class CashierBloc extends Bloc<CashierEvent, CashierState> {
  List<Cashier> cashiers = [];
  List<Expense> spends = [];
  List<Sale> payments = [];

  final CashierController _controller;

  CashierBloc(this._controller) : super(CashierInitial()) {
    on<CashierInit>(_getInit);
    on<CashierExportExcel>(_exportExcel);
    on<CashierExpenseExportExcel>(_expenseExportExcel);
    on<CashierRefundExportExcel>(_refundExportExcel);
    on<CashierGetExpense>(_getExpenses);
    on<CashierGetRefunds>(_getRefunds);
    on<CashierGetPayments>(_getPayments);
    on<CashierPaymentExportExcel>(_saleExportExcel);
  }

  Future<void> _exportExcel(CashierExportExcel event, Emitter emit) async {
    try {
      emit(CashierProcess());
      await _controller.exportExcel(event.cashiers);
      emit(CashierExportSuccess());
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _expenseExportExcel(CashierExpenseExportExcel event, Emitter emit) async {
    try {
      emit(CashierProcess());
      await _controller.expenseExportExcel(event.cashier, event.expenses);
      emit(CashierExportExpenseSuccess());
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _refundExportExcel(CashierRefundExportExcel event, Emitter emit) async {
    try {
      emit(CashierProcess());
      await _controller.refundExportExcel(event.cashier, event.refunds);
      emit(CashierExportExpenseSuccess());
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _saleExportExcel(CashierPaymentExportExcel event, Emitter emit) async {
    try {
      emit(CashierProcess());
      await _controller.paymentExportExcel(event.cashier, event.payments);
      emit(CashierExportPaymentSuccess());
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _getInit(CashierInit event, Emitter emit) async {
    try {
      emit(CashierLoad());
      cashiers = await _controller.getAll();
      emit(CashierProvideData(cashiers));
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _getExpenses(CashierGetExpense event, Emitter emit) async {
    try {
      emit(CashierLoadExpense());
      final expenses = await _controller.getExpenses(event.cashierId);
      emit(CashierProvideExpenses(expenses));
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _getRefunds(CashierGetRefunds event, Emitter emit) async {
    try {
      emit(CashierLoadRefund());
      final refunds = await _controller.getRefunds(event.cashierId);
      emit(CashierProvideRefunds(refunds));
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }

  Future<void> _getPayments(CashierGetPayments event, Emitter emit) async {
    try {
      emit(CashierLoadPayment());
      final payments = await _controller.getPayments(event.cashierId);
      emit(CashierProvidePayment(payments));
    } on CustomException catch (e) {
      emit(CashierFail(e.message));
    }
  }
}
