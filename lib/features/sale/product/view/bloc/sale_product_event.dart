part of 'sale_product_bloc.dart';

sealed class SaleProductEvent extends Equatable {
  const SaleProductEvent();

  @override
  List<Object> get props => [];
}

final class SaleProductInit extends SaleProductEvent {}

final class SaleProductSearch extends SaleProductEvent {
  final String value;

  const SaleProductSearch(this.value);
}
