part of 'sale_bloc.dart';

@immutable
sealed class SaleEvent {}

final class SaleInitEvent extends SaleEvent {}

final class SaleEmptyCartEvent extends SaleEvent {}

final class SaleDisplayListEvent extends SaleEvent {}

final class SaleAddStockToCartEvent extends SaleEvent {
  final Stock stock;

  SaleAddStockToCartEvent({required this.stock});
}

final class SaleEmptyEvent extends SaleEvent {}

final class SaleSearchEvent extends SaleEvent {
  final String value;
  final bool isCode;

  SaleSearchEvent({required this.value, this.isCode = false});
}

final class SaleCartAddItemEvent extends SaleEvent {
  final Cart cart;

  SaleCartAddItemEvent(this.cart);
}
