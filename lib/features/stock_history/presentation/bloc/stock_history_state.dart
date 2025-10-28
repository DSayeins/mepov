part of 'stock_history_bloc.dart';

@immutable
sealed class StockHistoryState {}

final class StockHistoryInitial extends StockHistoryState {}

final class StockHistoryLoaded extends StockHistoryState {}

final class StockHistoryFetchedList extends StockHistoryState {
  final List<StockHistory> actions;

  StockHistoryFetchedList(this.actions);
}

final class StockHistoryExceptionCatched extends StockHistoryState {
  final String message;

  StockHistoryExceptionCatched({required this.message});
}
