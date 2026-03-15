import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/expense_summary.dart';
import 'package:mepov/features/expense/controller/expense_controller.dart';

part 'expense_event.dart';
part 'expense_state.dart';

// ─────────────────────────────────────────────
//  EXPENSE BLOC
// ─────────────────────────────────────────────

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final ExpenseController _controller;

  List<Expense> _allExpenses = [];
  String _searchQuery = '';
  ExpensePeriod _period = ExpensePeriod.all;

  ExpenseBloc(this._controller) : super(const ExpenseInitial()) {
    on<ExpenseInit>(_onInit);
    on<ExpenseStore>(_onStore);
    on<ExpenseUpdate>(_onUpdate);
    on<ExpenseDelete>(_onDelete);
    on<ExpenseExportToExcel>(_onExportExcel);
    on<ExpenseGetSummary>(_onGetSummary);
    on<ExpenseSearch>(_onSearch);
    on<ExpenseFilterPeriod>(_onFilterPeriod);
  }

  ExpensePeriod get period => _period;

  // ───────────────────────────────────────────
  //  CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(ExpenseInit event, Emitter<ExpenseState> emit) async {
    try {
      emit(const ExpenseLoading());
      _allExpenses = await _controller.getAll();
      _emitFiltered(emit);
    } on CustomException catch (e) {
      emit(ExpenseError(e.message));
    }
  }

  // ───────────────────────────────────────────
  //  MUTATIONS
  // ───────────────────────────────────────────

  Future<void> _onStore(ExpenseStore event, Emitter<ExpenseState> emit) async {
    try {
      emit(const ExpenseProcessing());
      final expense = Expense(
        id: 0,
        cashierId: 0,
        amount: event.amount,
        date: DateTime.now(),
        description: event.description,
      );
      await _controller.store(expense);
      emit(const ExpenseSuccess());
      await _onInit(const ExpenseInit(), emit);
    } on CustomException catch (e) {
      emit(ExpenseError(e.message));
    }
  }

  Future<void> _onUpdate(ExpenseUpdate event, Emitter<ExpenseState> emit) async {
    try {
      emit(const ExpenseProcessing());
      await _controller.update(event.expense);
      emit(const ExpenseSuccess());
      await _onInit(const ExpenseInit(), emit);
    } on CustomException catch (e) {
      emit(ExpenseError(e.message));
    }
  }

  Future<void> _onDelete(ExpenseDelete event, Emitter<ExpenseState> emit) async {
    try {
      emit(const ExpenseLoading());
      await _controller.delete(event.id);
      await _onInit(const ExpenseInit(), emit);
    } on CustomException catch (e) {
      emit(ExpenseError(e.message));
    }
  }

  // ───────────────────────────────────────────
  //  RECHERCHE
  // ───────────────────────────────────────────

  void _onSearch(ExpenseSearch event, Emitter<ExpenseState> emit) {
    _searchQuery = event.query.trim().toLowerCase();
    _emitFiltered(emit);
  }

  void _onFilterPeriod(ExpenseFilterPeriod event, Emitter<ExpenseState> emit) {
    _period = event.period;
    _emitFiltered(emit);
  }

  // ───────────────────────────────────────────
  //  EXPORT
  // ───────────────────────────────────────────

  Future<void> _onExportExcel(ExpenseExportToExcel event, Emitter<ExpenseState> emit) async {
    try {
      emit(const ExpenseProcessing());
      await _controller.exportToExcel(_allExpenses);
      emit(const ExpenseExportSuccess());
    } on CustomException catch (e) {
      emit(ExpenseError(e.message));
    }
  }

  // ───────────────────────────────────────────
  //  RÉSUMÉ
  // ───────────────────────────────────────────

  Future<void> _onGetSummary(ExpenseGetSummary event, Emitter<ExpenseState> emit) async {
    try {
      emit(const ExpenseSummaryLoading());
      final data = await _controller.getSummary();
      emit(ExpenseSummaryLoaded(data));
    } on CustomException catch (e) {
      emit(ExpenseError(e.message));
    }
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  void _emitFiltered(Emitter<ExpenseState> emit) {
    final now = DateTime.now();
    var filtered = _allExpenses.where((e) {
      switch (_period) {
        case ExpensePeriod.today:
          return e.date.year == now.year && e.date.month == now.month && e.date.day == now.day;
        case ExpensePeriod.week:
          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          return e.date.isAfter(startOfWeek.subtract(const Duration(seconds: 1)));
        case ExpensePeriod.month:
          return e.date.year == now.year && e.date.month == now.month;
        case ExpensePeriod.all:
          return true;
      }
    }).toList();

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((e) => e.description.toLowerCase().contains(_searchQuery)).toList();
    }

    emit(ExpenseLoaded(List.unmodifiable(filtered)));
  }

  int get filteredTotal => state is ExpenseLoaded
      ? (state as ExpenseLoaded).expenses.fold(0, (s, e) => s + e.amount)
      : 0;
}
