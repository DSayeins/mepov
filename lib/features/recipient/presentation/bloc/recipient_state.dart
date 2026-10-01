part of 'recipient_bloc.dart';

sealed class RecipientState extends Equatable {
  const RecipientState();
  @override
  List<Object?> get props => [];
}

final class RecipientInitial extends RecipientState {
  const RecipientInitial();
}

final class RecipientLoading extends RecipientState {
  const RecipientLoading();
}

final class RecipientLoaded extends RecipientState {
  const RecipientLoaded(this.recipients);
  final List<Recipient> recipients;
  @override
  List<Object?> get props => [recipients];
}

final class RecipientFailure extends RecipientState {
  const RecipientFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
