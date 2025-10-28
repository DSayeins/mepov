part of 'stock_bloc.dart';

sealed class StockEvent extends Equatable {
  const StockEvent();

  @override
  List<Object?> get props => [];
}

final class StockFetchList extends StockEvent {}

final class StockStoreEvent extends StockEvent {
  final Map<String, dynamic> map;

  const StockStoreEvent(this.map);
}

final class StockSearchEvent extends StockEvent {
  final String value;

  const StockSearchEvent(this.value);

  @override
  List<Object?> get props => [value];
}

final class StockToExcelEvent extends StockEvent {}

final class StockRetrieveEvent extends StockEvent {
  final Map<String, dynamic> map;

  const StockRetrieveEvent(this.map);
}
