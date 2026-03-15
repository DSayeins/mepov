import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/sale/transaction/controller/transaction_controller.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

// ─────────────────────────────────────────────
//  TRANSACTION BLOC
//  Gestion des transactions et crédits
// ─────────────────────────────────────────────

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionController _controller;

  // Cache complet (source de vérité pour les filtres en mémoire)
  List<Sale> _allSales = [];
  List<Customer> _customers = [];

  TransactionBloc(this._controller) : super(const TransactionInitial()) {
    on<TransactionInit>(_onInit);
    on<TransactionLoad>(_onLoad);
    on<TransactionFilterByType>(_onFilterByType);
    on<TransactionFilterByStatus>(_onFilterByStatus);
    on<TransactionSearchByCustomer>(_onSearchByCustomer);
    on<TransactionLoadCustomers>(_onLoadCustomers);
    on<TransactionRefresh>(_onRefresh);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(TransactionInit event, Emitter<TransactionState> emit) async {
    await _loadData(event.cashierId, emit);
  }

  Future<void> _onLoad(TransactionLoad event, Emitter<TransactionState> emit) async {
    await _loadData(event.cashierId, emit);
  }

  Future<void> _loadData(int cashierId, Emitter<TransactionState> emit) async {
    try {
      emit(const TransactionLoading());
      _allSales = await _controller.getByCashier(cashierId);
      emit(TransactionLoaded(sales: List.unmodifiable(_allSales)));
    } catch (e) {
      emit(TransactionError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  FILTRES EN MÉMOIRE — pas de requête DB
  // ───────────────────────────────────────────

  void _onFilterByType(TransactionFilterByType event, Emitter<TransactionState> emit) {
    final filtered = event.type.isEmpty
        ? _allSales
        : _allSales.where((s) => s.type.toLowerCase() == event.type.toLowerCase()).toList();
    emit(TransactionLoaded(sales: List.unmodifiable(filtered)));
  }

  void _onFilterByStatus(TransactionFilterByStatus event, Emitter<TransactionState> emit) {
    final filtered = event.status.isEmpty
        ? _allSales
        : _allSales.where((s) => s.status.toLowerCase() == event.status.toLowerCase()).toList();
    emit(TransactionLoaded(sales: List.unmodifiable(filtered)));
  }

  void _onSearchByCustomer(TransactionSearchByCustomer event, Emitter<TransactionState> emit) {
    final filtered = event.customerId == 0
        ? _allSales
        : _allSales.where((s) => s.customerId == event.customerId).toList();
    emit(TransactionLoaded(sales: List.unmodifiable(filtered)));
  }

  // ───────────────────────────────────────────
  //  CLIENTS
  // ───────────────────────────────────────────

  Future<void> _onLoadCustomers(TransactionLoadCustomers event, Emitter<TransactionState> emit) async {
    try {
      emit(const TransactionLoadingCustomers());
      _customers = await _controller.getCustomers();
      emit(TransactionCustomersLoaded(customers: List.unmodifiable(_customers)));
    } catch (e) {
      emit(TransactionError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(TransactionRefresh event, Emitter<TransactionState> emit) async {
    await _loadData(event.cashierId, emit);
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  String _extractMessage(dynamic e) {
    if (e is CustomException) return e.message;
    return 'Une erreur est survenue';
  }

  List<Sale> get allSales => _allSales;
  List<Customer> get customers => _customers;
  bool get hasData => _allSales.isNotEmpty;
  int get salesCount => _allSales.length;
  int get creditsCount => _allSales.where((s) => s.type == 'crédit').length;
  int get totalSales => _allSales.fold<int>(0, (sum, s) => sum + s.net);
  int get totalCredits => _allSales.where((s) => s.type == 'crédit').fold<int>(0, (sum, s) => sum + s.remain);
}
