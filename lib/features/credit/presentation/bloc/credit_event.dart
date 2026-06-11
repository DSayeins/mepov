part of 'credit_bloc.dart';

sealed class CreditEvent extends Equatable {
  const CreditEvent();

  @override
  List<Object> get props => [];
}

final class LoadCreditsRequested extends CreditEvent {
  const LoadCreditsRequested();
}

final class ExportCreditsRequested extends CreditEvent {
  const ExportCreditsRequested(this.client);

  final Client client;

  @override
  List<Object> get props => [client];
}
