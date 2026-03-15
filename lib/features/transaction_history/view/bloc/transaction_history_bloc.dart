import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/transaction_history/controller/transaction_history_controller.dart';

part 'transaction_history_event.dart';
part 'transaction_history_state.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY BLOC
//  Gestion de l'historique des transactions
// ─────────────────────────────────────────────

class TransactionHistoryBloc extends Bloc<TransactionHistoryEvent, TransactionHistoryState> {
  final TransactionHistoryController _controller;

  // Cache local
  List<TransactionHistory> _transactions = [];

  TransactionHistoryBloc(this._controller) : super(const TransactionHistoryInitial()) {
    on<TransactionHistoryInit>(_onInit);
    on<TransactionHistoryLoad>(_onLoad);
    on<TransactionHistoryFilterByType>(_onFilterByType);
    on<TransactionHistoryFilterByDate>(_onFilterByDate);
    on<TransactionHistoryFilterByStatus>(_onFilterByStatus);
    on<TransactionHistorySearchByClient>(_onSearchByClient);
    on<TransactionHistoryFilterByDateRange>(_onFilterByDateRange);
    on<TransactionHistoryRefresh>(_onRefresh);
    on<TransactionHistoryExport>(_onExport);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(TransactionHistoryInit event, Emitter<TransactionHistoryState> emit) async {
    await _loadData(emit);
  }

  Future<void> _onLoad(TransactionHistoryLoad event, Emitter<TransactionHistoryState> emit) async {
    await _loadData(emit);
  }

  Future<void> _loadData(Emitter<TransactionHistoryState> emit) async {
    try {
      emit(const TransactionHistoryLoading());

      _transactions = await _controller.getAll();
      emit(TransactionHistoryLoaded(transactions: _transactions));
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  FILTRES ET RECHERCHE
  // ───────────────────────────────────────────

  Future<void> _onFilterByType(TransactionHistoryFilterByType event, Emitter<TransactionHistoryState> emit) async {
    try {
      emit(const TransactionHistoryLoading());

      _transactions = await _controller.filterByType(event.type);
      emit(TransactionHistoryLoaded(transactions: _transactions));
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
    }
  }

  Future<void> _onFilterByDate(TransactionHistoryFilterByDate event, Emitter<TransactionHistoryState> emit) async {
    try {
      emit(const TransactionHistoryLoading());

      _transactions = await _controller.filterByDate(event.date);
      emit(TransactionHistoryLoaded(transactions: _transactions));
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
    }
  }

  Future<void> _onFilterByStatus(TransactionHistoryFilterByStatus event, Emitter<TransactionHistoryState> emit) async {
    try {
      emit(const TransactionHistoryLoading());

      _transactions = await _controller.filterByStatus(event.status);
      emit(TransactionHistoryLoaded(transactions: _transactions));
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
    }
  }

  Future<void> _onSearchByClient(TransactionHistorySearchByClient event, Emitter<TransactionHistoryState> emit) async {
    try {
      emit(const TransactionHistoryLoading());

      _transactions = await _controller.searchByClient(event.query);
      emit(TransactionHistoryLoaded(transactions: _transactions));
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
    }
  }

  Future<void> _onFilterByDateRange(
    TransactionHistoryFilterByDateRange event,
    Emitter<TransactionHistoryState> emit,
  ) async {
    try {
      emit(const TransactionHistoryLoading());

      _transactions = await _controller.filterByDateRange(event.start, event.end);
      emit(TransactionHistoryLoaded(transactions: _transactions));
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(TransactionHistoryRefresh event, Emitter<TransactionHistoryState> emit) async {
    await _loadData(emit);
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  Future<void> _onExport(TransactionHistoryExport event, Emitter<TransactionHistoryState> emit) async {
    try {
      emit(const TransactionHistoryExporting());

      await _controller.exportExcel(transactions: event.transactions);

      emit(const TransactionHistoryExported());
    } catch (e) {
      emit(TransactionHistoryError(_extractMessage(e)));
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

  /// Helper : retourne toutes les transactions
  List<TransactionHistory> get transactions => _transactions;

  /// Helper : vérifie si des données sont chargées
  bool get hasData => _transactions.isNotEmpty;

  /// Helper : retourne le nombre total de transactions
  int get transactionsCount => _transactions.length;

  /// Helper : retourne le chiffre d'affaires total
  int get totalRevenue => _transactions.fold<int>(0, (sum, t) => sum + t.net);

  /// Helper : retourne le total payé
  int get totalPaid => _transactions.fold<int>(0, (sum, t) => sum + t.paid);

  /// Helper : retourne le total restant
  int get totalRemaining => _transactions.fold<int>(0, (sum, t) => sum + t.remain);
}
