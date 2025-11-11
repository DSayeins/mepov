part of 'customer_bloc.dart';

sealed class CustomerState extends Equatable {
  const CustomerState();

  @override
  List<Object> get props => [];
}

final class CustomerInitial extends CustomerState {}

final class CustomerLoad extends CustomerState {}

final class CustomerProcess extends CustomerState {}

final class CustomerSuccess extends CustomerState {}

final class CustomerDeleted extends CustomerState {}

final class CustomerFail extends CustomerState {
  final String message;

  const CustomerFail(this.message);
}

final class CustomerProvideData extends CustomerState {
  final List<Customer> customers;

  const CustomerProvideData(this.customers);
}
