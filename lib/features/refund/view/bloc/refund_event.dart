part of 'refund_bloc.dart';

// ─────────────────────────────────────────────
//  REFUND EVENTS
// ─────────────────────────────────────────────

sealed class RefundEvent extends Equatable {
  const RefundEvent();

  @override
  List<Object> get props => [];
}

/// Charge les ventes remboursables
final class RefundInit extends RefundEvent {
  const RefundInit();
}

/// Filtre par nom client ou numéro de vente
final class RefundSearch extends RefundEvent {
  final String query;
  const RefundSearch(this.query);

  @override
  List<Object> get props => [query];
}

/// Sélectionne une vente et charge ses articles
final class RefundSelectSale extends RefundEvent {
  final RefundableSale sale;
  const RefundSelectSale(this.sale);

  @override
  List<Object> get props => [sale];
}

/// Met à jour la quantité à rembourser pour un article (0 = désélectionner)
final class RefundUpdateItem extends RefundEvent {
  final int productId;
  final int quantity;
  const RefundUpdateItem({required this.productId, required this.quantity});

  @override
  List<Object> get props => [productId, quantity];
}

/// Valide et enregistre le remboursement
final class RefundSubmit extends RefundEvent {
  final String description;
  const RefundSubmit({this.description = ''});

  @override
  List<Object> get props => [description];
}

/// Réinitialise l'écran
final class RefundReset extends RefundEvent {
  const RefundReset();
}
