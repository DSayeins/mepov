part of 'movement_bloc.dart';

sealed class MovementState extends Equatable {
  const MovementState();

  @override
  List<Object> get props => [];
}

final class MovementInitial extends MovementState {}

final class MovementLoading extends MovementState {}

final class MovementProcessing extends MovementState {}

final class MovementLoaded extends MovementState {
  const MovementLoaded(this.movements);

  final List<Movement> movements;

  @override
  List<Object> get props => [movements];
}

final class MovementExporting extends MovementState {
  const MovementExporting(this.movements);

  final List<Movement> movements;

  @override
  List<Object> get props => [movements];
}

final class MovementExported extends MovementState {
  const MovementExported(this.movements);

  final List<Movement> movements;

  @override
  List<Object> get props => [movements];
}

final class MovementFailure extends MovementState {
  const MovementFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
