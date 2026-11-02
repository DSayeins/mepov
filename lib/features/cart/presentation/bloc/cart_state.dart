part of 'cart_bloc.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

final class CartInitial extends CartState {}

final class CartLoading extends CartState {}

final class CartReady extends CartState {
  const CartReady(this.items, {this.discount = 0});

  final List<SaleItem> items;

  /// Remise globale saisie sur la vente (montant).
  final int discount;

  bool contains(String productId) => items.any((i) => i.productId == productId);

  /// Somme des lignes, remises de ligne déduites.
  int get subtotal => items.fold<int>(0, (sum, i) => sum + i.subtotal);

  /// Remise globale appliquée : jamais plus que le sous-total.
  int get effectiveDiscount => discount > subtotal ? subtotal : discount;

  /// Montant à payer.
  int get total => subtotal - effectiveDiscount;

  bool get isEmpty => items.isEmpty;

  @override
  List<Object> get props => [items, discount];
}

final class CartFailure extends CartState {
  const CartFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
