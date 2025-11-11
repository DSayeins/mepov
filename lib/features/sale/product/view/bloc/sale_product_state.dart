part of 'sale_product_bloc.dart';

sealed class SaleProductState extends Equatable {
  const SaleProductState();

  @override
  List<Object> get props => [];
}

final class SaleProductInitial extends SaleProductState {}

final class SaleProductLoad extends SaleProductState {}

final class SaleProductProcess extends SaleProductState {}

final class SaleProductFail extends SaleProductState {
  final String message;

  const SaleProductFail(this.message);
}

final class SaleProductSuccess extends SaleProductState {}

final class SaleProductProvideData extends SaleProductState {
  final List<SaleProduct> products;

  const SaleProductProvideData(this.products);
}
