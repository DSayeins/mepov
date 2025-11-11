part of 'customer_bloc.dart';

sealed class CustomerEvent extends Equatable {
  const CustomerEvent();

  @override
  List<Object> get props => [];
}

final class CustomerInit extends CustomerEvent {}

final class CustomerStore extends CustomerEvent {
  final Map<String, dynamic> data;

  const CustomerStore(this.data);
}

final class CustomerUpdate extends CustomerEvent {
  final Customer customer;

  const CustomerUpdate(this.customer);
}

final class CustomerDelete extends CustomerEvent {
  final int id;

  const CustomerDelete(this.id);
}
