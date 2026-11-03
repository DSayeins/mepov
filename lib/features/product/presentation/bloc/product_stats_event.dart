part of 'product_stats_bloc.dart';

sealed class ProductStatsEvent extends Equatable {
  const ProductStatsEvent();

  @override
  List<Object?> get props => [];
}

/// Charge les indicateurs ; classements de ventes sur la période [from] (inclus) – [to] (exclu), sans
/// borne sur tout l'historique.
final class LoadProductStatsRequested extends ProductStatsEvent {
  const LoadProductStatsRequested({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}
