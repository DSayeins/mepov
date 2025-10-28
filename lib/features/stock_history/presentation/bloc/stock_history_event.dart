part of 'stock_history_bloc.dart';

@immutable
sealed class StockHistoryEvent {}

final class HistoryFetchList extends StockHistoryEvent {
  final int stockId;

  HistoryFetchList({required this.stockId});
}
