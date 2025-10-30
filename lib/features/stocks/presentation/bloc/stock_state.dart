part of 'stock_bloc.dart';

sealed class StockState extends Equatable {
  const StockState();

  @override
  List<Object> get props => [];
}

final class StockInitial extends StockState {}

final class StockLoad extends StockState {}

final class StockProvideData extends StockState {
  final List<StockData> stocks;

  const StockProvideData({required this.stocks});

  @override
  List<Object> get props => [stocks];
}

final class StockError extends StockState {
  final String message;

  const StockError({required this.message});
}

final class StockSearchState extends StockState {
  final List<Stock> search;

  const StockSearchState(this.search);

  @override
  List<Object> get props => [search];
}

final class StockSuccess extends StockState {
  final String message;

  const StockSuccess(this.message);
}
