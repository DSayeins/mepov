part of 'transfer_bloc.dart';

sealed class TransferEvent extends Equatable {
  const TransferEvent();
  @override
  List<Object?> get props => [];
}

final class LoadPendingRequested extends TransferEvent {
  const LoadPendingRequested();
}

final class SendTransferRequested extends TransferEvent {
  const SendTransferRequested({
    required this.toShop,
    required this.productName,
    required this.quantity,
  });

  /// Boutique de destination, choisie dans la liste du serveur.
  final Shop toShop;
  final String productName;
  final int quantity;

  @override
  List<Object?> get props => [toShop, productName, quantity];
}

final class LoadHistoryRequested extends TransferEvent {
  const LoadHistoryRequested();
}
