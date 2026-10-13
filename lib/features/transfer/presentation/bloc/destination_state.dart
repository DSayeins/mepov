part of 'destination_bloc.dart';

sealed class DestinationState extends Equatable {
  const DestinationState();

  @override
  List<Object?> get props => [];
}

final class DestinationInitial extends DestinationState {
  const DestinationInitial();
}

final class DestinationLoading extends DestinationState {
  const DestinationLoading();
}

final class DestinationLoaded extends DestinationState {
  const DestinationLoaded(this.shops);

  final List<Shop> shops;

  @override
  List<Object?> get props => [shops];
}

final class DestinationFailure extends DestinationState {
  const DestinationFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
