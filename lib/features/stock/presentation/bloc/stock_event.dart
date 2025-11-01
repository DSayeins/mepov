part of 'stock_bloc.dart';

sealed class StockEvent extends Equatable {
  const StockEvent();

  @override
  List<Object?> get props => [];
}

final class StockGetList extends StockEvent {}

final class StockAdd extends StockEvent {
  final StockData stockData;
  final Map<String, dynamic> data;

  const StockAdd(this.stockData, this.data);
}

final class StockSearch extends StockEvent {
  final String value;

  const StockSearch(this.value);

  @override
  List<Object?> get props => [value];
}

final class StockExportToExcel extends StockEvent {}

final class StockRetrieve extends StockEvent {
  final StockData stockData;
  final Map<String, dynamic> map;

  const StockRetrieve(this.stockData, this.map);
}

final class StockUpdate extends StockEvent {
  final StockData stockData;

  const StockUpdate(this.stockData);
}
