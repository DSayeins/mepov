part of 'out_of_stock_bloc.dart';

@immutable
sealed class OutOfStockState {}

final class OutOfStockInitial extends OutOfStockState {}

final class OutOfStockLoad extends OutOfStockState {}

final class OutOfStockExceptionCatch extends OutOfStockState {
  final String message;

  OutOfStockExceptionCatch(this.message);
}

final class OutOfStockDisplay extends OutOfStockState {
  final List<Stock> stocks;

  OutOfStockDisplay(this.stocks);
}
