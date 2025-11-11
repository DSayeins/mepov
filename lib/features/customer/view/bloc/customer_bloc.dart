import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/controller/customer_controller.dart';

part 'customer_event.dart';
part 'customer_state.dart';

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerController _controller;

  List<Customer> customers = [];

  CustomerBloc(this._controller) : super(CustomerInitial()) {
    on<CustomerInit>(_onInit);
    on<CustomerStore>(_onStore);
    on<CustomerUpdate>(_onUpdate);
    on<CustomerDelete>(_onDelete);
  }

  Future<void> _onInit(CustomerInit event, Emitter emit) async {
    try {
      emit(CustomerLoad());
      customers = await _controller.getCustomers();
      emit(CustomerProvideData(customers));
    } on CustomException catch (e) {
      emit(CustomerFail(e.message));
    }
  }

  Future<void> _onStore(CustomerStore event, Emitter emit) async {
    try {
      emit(CustomerProcess());
      await _controller.store(Customer.fromMap(event.data));
      emit(CustomerSuccess());
    } on CustomException catch (e) {
      emit(CustomerFail(e.message));
    }
  }

  Future<void> _onUpdate(CustomerUpdate event, Emitter emit) async {
    try {
      emit(CustomerProcess());
      await _controller.update(event.customer);
      emit(CustomerSuccess());
    } on CustomException catch (e) {
      emit(CustomerFail(e.message));
    }
  }

  Future<void> _onDelete(CustomerDelete event, Emitter emit) async {
    try {
      emit(CustomerLoad());
      await _controller.delete(event.id);
      emit(CustomerDeleted());
    } on CustomException catch (e) {
      emit(CustomerFail(e.message));
    }
  }
}
