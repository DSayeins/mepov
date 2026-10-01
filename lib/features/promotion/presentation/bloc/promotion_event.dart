part of 'promotion_bloc.dart';

sealed class PromotionEvent extends Equatable {
  const PromotionEvent();
  @override
  List<Object?> get props => [];
}

final class LoadPromotionsRequested extends PromotionEvent {
  const LoadPromotionsRequested();
}

final class CreatePromotionRequested extends PromotionEvent {
  const CreatePromotionRequested({
    required this.productIds,
    required this.productNames,
    required this.type,
    required this.value,
    required this.startDate,
    required this.endDate,
  });

  final List<String> productIds;
  final List<String> productNames;
  final DiscountType type;
  final int value;
  final DateTime startDate;
  final DateTime endDate;

  @override
  List<Object?> get props => [productIds, type, value, startDate, endDate];
}

final class DeletePromotionRequested extends PromotionEvent {
  const DeletePromotionRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}
