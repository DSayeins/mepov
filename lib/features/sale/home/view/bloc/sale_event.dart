part of 'sale_bloc.dart';

// ─────────────────────────────────────────────
//  SALE EVENTS
// ─────────────────────────────────────────────

sealed class SaleEvent extends Equatable {
  const SaleEvent();

  @override
  List<Object> get props => [];
}

/// Calcule le total du panier
final class SaleCalculate extends SaleEvent {
  final List<CartData> carts;

  const SaleCalculate(this.carts);

  @override
  List<Object> get props => [carts];
}

/// Vente au comptant
final class SaleCashSale extends SaleEvent {
  final int net;
  final String transactionType;
  final String paymentMethod;

  const SaleCashSale({
    required this.net,
    required this.transactionType,
    required this.paymentMethod,
  });

  @override
  List<Object> get props => [net, transactionType, paymentMethod];
}

/// Vente à crédit
final class SaleCreditSale extends SaleEvent {
  final int net;
  final int customerId;
  final String transactionType;

  const SaleCreditSale({
    required this.net,
    required this.customerId,
    required this.transactionType,
  });

  @override
  List<Object> get props => [net, customerId, transactionType];
}

/// Remboursement
final class SaleRefund extends SaleEvent {
  final int net;
  final String description;

  const SaleRefund({
    required this.net,
    required this.description,
  });

  @override
  List<Object> get props => [net, description];
}

/// Réinitialise le panier
final class SaleReset extends SaleEvent {
  const SaleReset();
}
