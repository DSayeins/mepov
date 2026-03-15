import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/purchase_order.dart';
import 'package:mepov/cores/models/purchase_order_item.dart';
import 'package:mepov/features/purchase_order/controller/purchase_order_controller.dart';

part 'purchase_order_event.dart';
part 'purchase_order_state.dart';

class PurchaseOrderBloc extends Bloc<PurchaseOrderEvent, PurchaseOrderState> {
  PurchaseOrderBloc(this._controller) : super(PurchaseOrderInitial()) {
    on<PurchaseOrderInit>(_onInit);
    on<PurchaseOrderCreate>(_onCreate);
    on<PurchaseOrderReceive>(_onReceive);
    on<PurchaseOrderDelete>(_onDelete);
    on<PurchaseOrderLoadItems>(_onLoadItems);
  }

  final PurchaseOrderController _controller;

  Future<void> _onInit(PurchaseOrderInit event, Emitter emit) async {
    emit(PurchaseOrderLoading());
    try {
      final orders = await _controller.getAll();
      emit(PurchaseOrderLoaded(orders));
    } catch (e) {
      emit(PurchaseOrderError(e.toString()));
    }
  }

  Future<void> _onCreate(PurchaseOrderCreate event, Emitter emit) async {
    emit(PurchaseOrderProcessing());
    try {
      await _controller.create(order: event.order, items: event.items);
      final orders = await _controller.getAll();
      emit(PurchaseOrderCreated());
      emit(PurchaseOrderLoaded(orders));
    } catch (e) {
      emit(PurchaseOrderError(e.toString()));
    }
  }

  Future<void> _onReceive(PurchaseOrderReceive event, Emitter emit) async {
    emit(PurchaseOrderProcessing());
    try {
      await _controller.receive(event.order);
      final orders = await _controller.getAll();
      emit(PurchaseOrderReceived());
      emit(PurchaseOrderLoaded(orders));
    } catch (e) {
      emit(PurchaseOrderError(e.toString()));
    }
  }

  Future<void> _onDelete(PurchaseOrderDelete event, Emitter emit) async {
    emit(PurchaseOrderProcessing());
    try {
      await _controller.delete(event.id);
      final orders = await _controller.getAll();
      emit(PurchaseOrderDeleted());
      emit(PurchaseOrderLoaded(orders));
    } catch (e) {
      emit(PurchaseOrderError(e.toString()));
    }
  }

  Future<void> _onLoadItems(PurchaseOrderLoadItems event, Emitter emit) async {
    try {
      final items = await _controller.getItems(event.orderId);
      emit(PurchaseOrderItemsLoaded(items, event.orderId));
    } catch (e) {
      emit(PurchaseOrderError(e.toString()));
    }
  }
}
