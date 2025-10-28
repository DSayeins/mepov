import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/features/stock_history/domain/usecases/stock_history_get_all.dart';
import 'package:meta/meta.dart';

part 'stock_history_event.dart';
part 'stock_history_state.dart';

class StockHistoryBloc extends Bloc<StockHistoryEvent, StockHistoryState> {
  final StockHistoryGetAll _fetchAll;

  StockHistoryBloc({required fetchAll})
      : _fetchAll = fetchAll,
        super(StockHistoryInitial()) {
    on<HistoryFetchList>(_onHistoryFetchList);
  }

  Future<void> _onHistoryFetchList(HistoryFetchList event, Emitter emit) async {
    try {
      emit(StockHistoryLoaded());
      var actions = await _fetchAll(event.stockId);
      emit(StockHistoryFetchedList(actions));
    } on CustomException catch (e) {
      emit(StockHistoryExceptionCatched(message: e.message));
    }
  }
}
