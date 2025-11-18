import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/transaction_history/controller/transaction_history_controller.dart';

part 'transaction_history_event.dart';
part 'transaction_history_state.dart';

class TransactionHistoryBloc
    extends Bloc<TransactionHistoryEvent, TransactionHistoryState> {
  final TransactionHistoryController _controller;

  List<TransactionHistory> transactions = [];

  TransactionHistoryBloc(this._controller)
      : super(TransactionHistoryInitial()) {
    on<TransactionHistoryGetAll>(_onGetAll);
    on<TransactionHistoryFilterByType>(_onFilterByType);
    on<TransactionHistoryFilterByDate>(_onFilterByDate);
  }

  Future<void> _onGetAll(TransactionHistoryGetAll evnt, Emitter emit) async {
    try {
      emit(TransactionHistoryLoad());
      transactions = await _controller.getAll();
      emit(TransactionHistoryProvide(transactions));
    } on CustomException catch (e) {
      emit(TransactionHistoryFail(e.message));
    }
  }

  Future<void> _onFilterByType(
      TransactionHistoryFilterByType event, Emitter emit) async {
    try {
      emit(TransactionHistoryLoad());
      final value = event.value != 'aucun' ? event.value : null;
      transactions = await _controller.searchByType(value);
      emit(TransactionHistoryProvide(transactions));
    } on CustomException catch (e) {
      emit(TransactionHistoryFail(e.message));
    }
  }

  Future<void> _onFilterByDate(
      TransactionHistoryFilterByDate event, Emitter emit) async {
    try {
      emit(TransactionHistoryLoad());
      transactions = await _controller.searchByDate(event.value);
      emit(TransactionHistoryProvide(transactions));
    } on CustomException catch (e) {
      emit(TransactionHistoryFail(e.message));
    }
  }
}
