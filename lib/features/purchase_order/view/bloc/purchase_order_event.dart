part of 'purchase_order_bloc.dart';

sealed class PurchaseOrderEvent extends Equatable {
  const PurchaseOrderEvent();
  @override
  List<Object?> get props => [];
}

final class PurchaseOrderInit extends PurchaseOrderEvent {
  const PurchaseOrderInit();
}

final class PurchaseOrderCreate extends PurchaseOrderEvent {
  const PurchaseOrderCreate({required this.order, required this.items});
  final PurchaseOrder order;
  final List<PurchaseOrderItem> items;
  @override
  List<Object?> get props => [order, items];
}

final class PurchaseOrderReceive extends PurchaseOrderEvent {
  const PurchaseOrderReceive(this.order);
  final PurchaseOrder order;
  @override
  List<Object?> get props => [order];
}

final class PurchaseOrderDelete extends PurchaseOrderEvent {
  const PurchaseOrderDelete(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}

final class PurchaseOrderLoadItems extends PurchaseOrderEvent {
  const PurchaseOrderLoadItems(this.orderId);
  final int orderId;
  @override
  List<Object?> get props => [orderId];
}
