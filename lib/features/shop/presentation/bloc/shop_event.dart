part of 'shop_bloc.dart';

sealed class ShopEvent extends Equatable {
  const ShopEvent();

  @override
  List<Object> get props => [];
}

final class LoadShopsRequested extends ShopEvent {
  const LoadShopsRequested();
}

final class SelectShopRequested extends ShopEvent {
  const SelectShopRequested(this.shop);

  final Shop shop;

  @override
  List<Object> get props => [shop];
}
