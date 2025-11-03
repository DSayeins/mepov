part of 'payment_bloc.dart';

@immutable
sealed class PaymentEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CalculateAmount extends PaymentEvent {
  final List<CartData> carts;

  CalculateAmount(this.carts);
}

final class PaymentStore extends PaymentEvent {
  final Map<String, dynamic> data;

  PaymentStore(this.data);
}

final class PaymentFetchAll extends PaymentEvent {
  final int cashRegisterID;

  PaymentFetchAll(this.cashRegisterID);
}

final class PaymentCalculate extends PaymentEvent {
  final List<CartData> carts;

  PaymentCalculate(this.carts);
}
