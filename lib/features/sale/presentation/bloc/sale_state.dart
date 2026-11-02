part of 'sale_bloc.dart';

sealed class SaleState extends Equatable {
  const SaleState();

  @override
  List<Object?> get props => [];
}

final class SaleInitial extends SaleState {}

final class SaleLoading extends SaleState {}

final class SaleProcessing extends SaleState {}

final class SaleLoaded extends SaleState {
  const SaleLoaded(this.sales);

  final List<Sale> sales;

  @override
  List<Object?> get props => [sales];
}

final class SaleCreated extends SaleState {
  const SaleCreated(this.type);

  /// Distingue une vente d'un remboursement pour le message de confirmation.
  final SaleType type;

  @override
  List<Object?> get props => [type];
}

final class SaleItemsLoading extends SaleState {}

final class SaleItemsLoaded extends SaleState {
  const SaleItemsLoaded(this.items);

  final List<SaleItem> items;

  @override
  List<Object?> get props => [items];
}

final class SaleFailure extends SaleState {
  const SaleFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SaleExporting extends SaleState {}

final class SaleExported extends SaleState {
  const SaleExported({this.path});

  final String? path;

  @override
  List<Object?> get props => [path];
}
