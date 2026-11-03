part of 'product_stats_bloc.dart';

sealed class ProductStatsState extends Equatable {
  const ProductStatsState();

  @override
  List<Object?> get props => [];
}

final class ProductStatsInitial extends ProductStatsState {}

final class ProductStatsLoading extends ProductStatsState {}

final class ProductStatsLoaded extends ProductStatsState {
  const ProductStatsLoaded(this.stats);

  final ProductStats stats;

  @override
  List<Object?> get props => [stats];
}

final class ProductStatsFailure extends ProductStatsState {
  const ProductStatsFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
