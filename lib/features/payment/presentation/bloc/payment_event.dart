part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

/// Règle [amount] sur les ventes à crédit en attente de [client].
final class PayCreditRequested extends PaymentEvent {
  const PayCreditRequested({required this.client, required this.amount, required this.method});

  final Client client;
  final int amount;
  final PaymentMethod method;

  @override
  List<Object> get props => [client, amount, method];
}
