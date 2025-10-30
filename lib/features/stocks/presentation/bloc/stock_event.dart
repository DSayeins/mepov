part of 'stock_bloc.dart';

sealed class StockEvent extends Equatable {
  const StockEvent();

  @override
  List<Object?> get props => [];
}

final class StockGetList extends StockEvent {}

final class StockStore extends StockEvent {
  final Map<String, dynamic> map;

  const StockStore(this.map);
}

final class StockSearch extends StockEvent {
  final String value;

  const StockSearch(this.value);

  @override
  List<Object?> get props => [value];
}

final class StockExportToExcel extends StockEvent {}

final class StockRetrieve extends StockEvent {
  final Map<String, dynamic> map;

  const StockRetrieve(this.map);
}
