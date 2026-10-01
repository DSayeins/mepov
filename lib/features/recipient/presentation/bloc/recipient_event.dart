part of 'recipient_bloc.dart';

sealed class RecipientEvent extends Equatable {
  const RecipientEvent();
  @override
  List<Object?> get props => [];
}

final class LoadRecipientsRequested extends RecipientEvent {
  const LoadRecipientsRequested();
}

final class CreateRecipientRequested extends RecipientEvent {
  const CreateRecipientRequested(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

final class DeleteRecipientRequested extends RecipientEvent {
  const DeleteRecipientRequested(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}
