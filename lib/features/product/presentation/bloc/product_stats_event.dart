part of 'product_stats_bloc.dart';

sealed class ProductStatsEvent extends Equatable {
  const ProductStatsEvent();

  @override
  List<Object> get props => [];
}

final class LoadProductStatsRequested extends ProductStatsEvent {
  const LoadProductStatsRequested();
}
