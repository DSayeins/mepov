part of 'transaction_history_bloc.dart';

sealed class TransactionHistoryState extends Equatable {
  const TransactionHistoryState();
  
  @override
  List<Object> get props => [];
}

final class TransactionHistoryInitial extends TransactionHistoryState {}
