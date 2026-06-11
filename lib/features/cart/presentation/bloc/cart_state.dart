part of 'cart_bloc.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

final class CartInitial extends CartState {}

final class CartLoading extends CartState {}

final class CartReady extends CartState {
  const CartReady(this.items);

  final List<SaleItem> items;

  bool contains(String productId) => items.any((i) => i.productId == productId);

  int get total => items.fold<int>(0, (sum, i) => sum + i.subtotal);

  bool get isEmpty => items.isEmpty;

  @override
  List<Object> get props => [items];
}

final class CartFailure extends CartState {
  const CartFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
