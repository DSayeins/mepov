part of 'transfer_bloc.dart';

sealed class TransferState extends Equatable {
  const TransferState();
  @override
  List<Object?> get props => [];
}

final class TransferInitial extends TransferState {}

final class TransferLoading extends TransferState {}

final class PendingLoaded extends TransferState {
  const PendingLoaded(this.transfers);
  final List<Transfer> transfers;
  @override
  List<Object?> get props => [transfers];
}

final class TransferSent extends TransferState {
  const TransferSent({required this.queued});
  final bool queued;
  @override
  List<Object?> get props => [queued];
}

final class HistoryLoaded extends TransferState {
  const HistoryLoaded(this.transfers);
  final List<Transfer> transfers;
  @override
  List<Object?> get props => [transfers];
}

final class TransferFailure extends TransferState {
  const TransferFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
