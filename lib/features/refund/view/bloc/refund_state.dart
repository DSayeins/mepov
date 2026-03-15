part of 'refund_bloc.dart';

// ─────────────────────────────────────────────
//  REFUND STATES
// ─────────────────────────────────────────────

sealed class RefundState extends Equatable {
  const RefundState();

  @override
  List<Object?> get props => [];
}

/// État initial
final class RefundInitial extends RefundState {
  const RefundInitial();
}

/// Chargement initial des ventes
final class RefundLoading extends RefundState {
  const RefundLoading();
}

/// État principal — ventes chargées, sélection optionnelle
final class RefundReady extends RefundState {
  final List<RefundableSale> allSales;
  final List<RefundableSale> filteredSales;
  final String query;
  final RefundableSale? selectedSale;
  final List<SaleItem> saleItems;
  final Map<int, int> selectedItems; // productId → quantité à rembourser
  final bool isLoadingItems;
  final bool isSubmitting;

  const RefundReady({
    required this.allSales,
    required this.filteredSales,
    required this.query,
    required this.selectedSale,
    required this.saleItems,
    required this.selectedItems,
    required this.isLoadingItems,
    required this.isSubmitting,
  });

  /// Montant total à rembourser
  int get totalRefund => saleItems
      .where((i) => (selectedItems[i.productId] ?? 0) > 0)
      .fold(0, (sum, i) => sum + (i.price ?? 0) * selectedItems[i.productId]!);

  /// Convertit les articles sélectionnés en CartData pour le controller
  List<CartData> toCartDataList() {
    return saleItems
        .where((i) => (selectedItems[i.productId] ?? 0) > 0)
        .map((i) => CartData(
              productId: i.productId,
              name: i.name ?? '',
              description: '',
              quantity: selectedItems[i.productId]!,
              price: i.price ?? 0,
              max: i.quantity,
              discount: 0,
            ))
        .toList();
  }

  @override
  List<Object?> get props => [
        filteredSales,
        query,
        selectedSale,
        saleItems,
        selectedItems,
        isLoadingItems,
        isSubmitting,
      ];
}

/// Remboursement enregistré avec succès
final class RefundCompleted extends RefundState {
  const RefundCompleted();
}

/// Erreur
final class RefundError extends RefundState {
  final String message;
  const RefundError(this.message);

  @override
  List<Object?> get props => [message];
}
