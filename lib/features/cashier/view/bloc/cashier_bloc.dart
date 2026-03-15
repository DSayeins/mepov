import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_sumary.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cashier/controller/cashier_controller.dart';

part 'cashier_event.dart';
part 'cashier_state.dart';

// ─────────────────────────────────────────────
//  CASHIER BLOC
//  Gestion des états et événements des caisses
// ─────────────────────────────────────────────

class CashierBloc extends Bloc<CashierEvent, CashierState> {
  final CashierController _controller;

  // Cache pour éviter les rechargements inutiles
  List<Cashier> _cachedCashiers = [];

  CashierBloc(this._controller) : super(CashierInitial()) {
    on<CashierInit>(_onInit);
    on<CashierFilter>(_onFilter);
    on<CashierGetExpense>(_onGetExpenses);
    on<CashierGetRefunds>(_onGetRefunds);
    on<CashierGetPayments>(_onGetPayments);
    on<CashierGetPaymentSummary>(_onGetPaymentSummary);
    on<CashierGetSale>(_onGetSale);
    on<CashierGetSaleItems>(_onGetSaleItems);
    on<CashierExportExcel>(_onExportExcel);
    on<CashierExportExpenses>(_onExportExpenses);
    on<CashierExportRefunds>(_onExportRefunds);
    on<CashierExportSales>(_onExportSales);
    on<CashierExportPayments>(_onExportPayments);
    on<CashierExportProductSummary>(_onExportProductSummary);
    on<CashierSetOpeningBalance>(_onSetOpeningBalance);
    on<CashierCloseCashier>(_onCloseCashier);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & FILTRES
  // ───────────────────────────────────────────

  Future<void> _onInit(CashierInit event, Emitter<CashierState> emit) async {
    try {
      emit(CashierLoading());
      _cachedCashiers = await _controller.getAll();
      emit(CashierDataLoaded(_cachedCashiers));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onFilter(CashierFilter event, Emitter<CashierState> emit) async {
    try {
      emit(CashierLoading());
      _cachedCashiers = await _controller.filter(event.start, event.end);
      emit(CashierDataLoaded(_cachedCashiers, start: event.start, end: event.end));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  DONNÉES CAISSE
  // ───────────────────────────────────────────

  Future<void> _onGetExpenses(CashierGetExpense event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExpensesLoading());
      final expenses = await _controller.getExpenses(event.cashierId);
      emit(CashierExpensesLoaded(expenses));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onGetRefunds(CashierGetRefunds event, Emitter<CashierState> emit) async {
    try {
      emit(CashierRefundsLoading());
      final refunds = await _controller.getRefunds(event.cashierId);
      emit(CashierRefundsLoaded(refunds));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onGetPayments(CashierGetPayments event, Emitter<CashierState> emit) async {
    try {
      emit(CashierPaymentsLoading());
      final payments = await _controller.getPayments(event.cashierId);
      emit(CashierPaymentsLoaded(payments));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onGetPaymentSummary(CashierGetPaymentSummary event, Emitter<CashierState> emit) async {
    try {
      emit(CashierPaymentSummaryLoading());
      final summaries = await _controller.getPaymentSummary(event.cashierId);
      emit(CashierPaymentSummaryLoaded(summaries));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onGetSale(CashierGetSale event, Emitter<CashierState> emit) async {
    try {
      emit(CashierSaleLoading());
      final sale = await _controller.getSaleById(event.saleId);
      emit(CashierSaleLoaded(sale));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onGetSaleItems(CashierGetSaleItems event, Emitter<CashierState> emit) async {
    try {
      emit(CashierSaleItemsLoading());
      final items = await _controller.getSaleItemsBySale(event.saleId);
      emit(CashierSaleItemsLoaded(items));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  EXPORTS EXCEL
  // ───────────────────────────────────────────

  Future<void> _onExportExcel(CashierExportExcel event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExporting());
      await _controller.exportCashiersList(event.cashiers);
      emit(CashierExportSuccess());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onExportExpenses(CashierExportExpenses event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExporting());
      await _controller.exportExpenses(event.cashier, event.expenses);
      emit(CashierExportSuccess());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onExportRefunds(CashierExportRefunds event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExporting());
      await _controller.exportRefunds(event.cashier, event.refunds);
      emit(CashierExportSuccess());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onExportSales(CashierExportSales event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExporting());
      await _controller.exportSales(event.cashier, event.sales);
      emit(CashierExportSuccess());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onExportPayments(CashierExportPayments event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExporting());
      await _controller.exportPayments(event.cashier, event.payments);
      emit(CashierExportSuccess());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onExportProductSummary(CashierExportProductSummary event, Emitter<CashierState> emit) async {
    try {
      emit(CashierExporting());
      final data = await _controller.getAllData(event.start, event.end);
      await _controller.exportProductSummary(data, start: event.start, end: event.end);
      emit(CashierExportSuccess());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  String _extractMessage(dynamic exception) {
    if (exception is CustomException) {
      debugPrint(exception.message);
      return exception.message;
    }
    return 'Une erreur est survenue';
  }

  // ───────────────────────────────────────────
  //  OUVERTURE / CLÔTURE
  // ───────────────────────────────────────────

  Future<void> _onSetOpeningBalance(CashierSetOpeningBalance event, Emitter<CashierState> emit) async {
    try {
      emit(CashierLoading());
      await _controller.setOpeningBalance(event.cashierId, event.amount);
      emit(CashierOpeningBalanceSet());
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  Future<void> _onCloseCashier(CashierCloseCashier event, Emitter<CashierState> emit) async {
    try {
      emit(CashierLoading());
      await _controller.closeCashier(event.cashierId, event.physicalCount);
      final cashier = await _controller.getLast();
      emit(CashierClosed(cashier!));
      clearCache();
      _cachedCashiers = await _controller.getAll();
      emit(CashierDataLoaded(_cachedCashiers));
    } catch (e) {
      emit(CashierError(_extractMessage(e)));
    }
  }

  /// Reset le cache (à appeler après ajout/modification)
  void clearCache() => _cachedCashiers = [];
}
