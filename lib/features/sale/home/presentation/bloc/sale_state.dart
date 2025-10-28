part of 'sale_bloc.dart';

@immutable
sealed class SaleState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class SaleCartInitial extends SaleState {}

final class SaleLoad extends SaleState {}

final class SaleFetchList extends SaleState {
  final List<Stock> stocks;

  SaleFetchList({required this.stocks});

  @override
  List<Object?> get props => [stocks];
}

final class SaleError extends SaleState {
  final String message;

  SaleError({required this.message});
}

final class SaleAddedStockToCart extends SaleState {
  final List<Stock> stocks;

  SaleAddedStockToCart({required this.stocks});
}

final class SaleSearchState extends SaleState {
  final List<Stock> stocks;

  SaleSearchState(this.stocks);

  @override
  List<Object?> get props => [stocks];
}

final class SaleCartUpdated extends SaleState {
  final List<Cart> carts;

  SaleCartUpdated(this.carts);

  @override
  List<Object?> get props => [];
}
