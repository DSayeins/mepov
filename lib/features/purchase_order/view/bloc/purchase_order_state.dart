part of 'purchase_order_bloc.dart';

sealed class PurchaseOrderState extends Equatable {
  const PurchaseOrderState();
  @override
  List<Object?> get props => [];
}

final class PurchaseOrderInitial extends PurchaseOrderState {}

final class PurchaseOrderLoading extends PurchaseOrderState {}

final class PurchaseOrderProcessing extends PurchaseOrderState {}

final class PurchaseOrderLoaded extends PurchaseOrderState {
  const PurchaseOrderLoaded(this.orders);
  final List<PurchaseOrder> orders;
  @override
  List<Object?> get props => [orders];
}

final class PurchaseOrderItemsLoaded extends PurchaseOrderState {
  const PurchaseOrderItemsLoaded(this.items, this.orderId);
  final List<PurchaseOrderItem> items;
  final int orderId;
  @override
  List<Object?> get props => [items, orderId];
}

final class PurchaseOrderCreated extends PurchaseOrderState {}

final class PurchaseOrderReceived extends PurchaseOrderState {}

final class PurchaseOrderDeleted extends PurchaseOrderState {}

final class PurchaseOrderError extends PurchaseOrderState {
  const PurchaseOrderError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
