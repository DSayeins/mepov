part of 'promotion_bloc.dart';

sealed class PromotionState extends Equatable {
  const PromotionState();
  @override
  List<Object?> get props => [];
}

final class PromotionInitial extends PromotionState {}

final class PromotionLoading extends PromotionState {}

final class PromotionLoaded extends PromotionState {
  const PromotionLoaded(this.promotions);
  final List<Promotion> promotions;
  @override
  List<Object?> get props => [promotions];
}

final class PromotionFailure extends PromotionState {
  const PromotionFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
