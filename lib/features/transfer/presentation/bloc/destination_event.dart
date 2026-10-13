part of 'destination_bloc.dart';

sealed class DestinationEvent extends Equatable {
  const DestinationEvent();

  @override
  List<Object?> get props => [];
}

final class LoadDestinationsRequested extends DestinationEvent {
  const LoadDestinationsRequested();
}
