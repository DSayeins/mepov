import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'transaction_history_event.dart';
part 'transaction_history_state.dart';

class TransactionHistoryBloc extends Bloc<TransactionHistoryEvent, TransactionHistoryState> {
  TransactionHistoryBloc() : super(TransactionHistoryInitial()) {
    on<TransactionHistoryEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
