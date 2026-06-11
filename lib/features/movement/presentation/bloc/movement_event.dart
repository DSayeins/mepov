part of 'movement_bloc.dart';

sealed class MovementEvent extends Equatable {
  const MovementEvent();

  @override
  List<Object> get props => [];
}

final class LoadMovementsRequested extends MovementEvent {
  const LoadMovementsRequested(this.productId);

  final String productId;

  @override
  List<Object> get props => [productId];
}

final class CreateMovementRequested extends MovementEvent {
  const CreateMovementRequested(this.movement);

  final Movement movement;

  @override
  List<Object> get props => [movement];
}

final class UpdateMovementRequested extends MovementEvent {
  const UpdateMovementRequested(this.movement);

  final Movement movement;

  @override
  List<Object> get props => [movement];
}

final class ExportMovementsRequested extends MovementEvent {
  const ExportMovementsRequested({required this.productName, required this.movements});

  final String productName;
  final List<Movement> movements;

  @override
  List<Object> get props => [productName, movements];
}
