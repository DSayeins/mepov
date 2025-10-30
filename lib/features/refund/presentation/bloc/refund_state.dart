part of 'refund_bloc.dart';

sealed class RefundState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class RefundInitial extends RefundState {}

final class RefundProvideList extends RefundState {
  final List<Refund> refunds;

  RefundProvideList(this.refunds);
}

final class RefundFail extends RefundState {
  final String message;

  RefundFail(this.message);
}

final class RefundLoad extends RefundState {}

final class RefundInitFinished extends RefundState {
  final List<Product> products;
  final Cashier register;

  RefundInitFinished(this.products, this.register);
}

final class RefundSearchState extends RefundState {
  final List<Refund> refund;

  RefundSearchState(this.refund);

  @override
  List<Object?> get props => [refund];
}
