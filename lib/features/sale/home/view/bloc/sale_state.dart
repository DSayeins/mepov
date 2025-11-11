part of 'sale_bloc.dart';

sealed class SaleState extends Equatable {
  const SaleState();

  @override
  List<Object> get props => [];
}

final class SaleInitial extends SaleState {}

final class SaleProcess extends SaleState {}

final class SaleFail extends SaleState {
  final String message;

  const SaleFail(this.message);
}

final class SaleSuccess extends SaleState {}

final class SaleUpdated extends SaleState {
  final int amount;

  const SaleUpdated(this.amount);
}
