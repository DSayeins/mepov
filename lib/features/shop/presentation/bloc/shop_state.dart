part of 'shop_bloc.dart';

sealed class ShopState extends Equatable {
  const ShopState();

  @override
  List<Object> get props => [];
}

final class ShopInitial extends ShopState {}

final class ShopLoading extends ShopState {}

final class ShopLoaded extends ShopState {
  const ShopLoaded(this.shops);

  final List<Shop> shops;

  @override
  List<Object> get props => [shops];
}

final class ShopSelected extends ShopState {
  const ShopSelected(this.shop);

  final Shop shop;

  @override
  List<Object> get props => [shop];
}

final class ShopFailure extends ShopState {
  const ShopFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
