part of 'movement_bloc.dart';

sealed class MovementState extends Equatable {
  const MovementState();

  @override
  List<Object?> get props => [];
}

final class MovementInitial extends MovementState {}

final class MovementLoad extends MovementState {}

final class MovementProductLoad extends MovementState {}

final class MovementProcess extends MovementState {}

final class MovementProvideData extends MovementState {
  final List<Movement> movements;
  final Product product;

  const MovementProvideData(this.movements, this.product);
}

final class MovementProvideRefreshingData extends MovementState {
  final List<Movement> movements;

  const MovementProvideRefreshingData(this.movements);
}

final class MovementProvideProduct extends MovementState {
  final Product product;

  const MovementProvideProduct(this.product);
}

final class MovementSuccess extends MovementState {}

final class MovementExportSuccess extends MovementState {}

final class MovementFail extends MovementState {
  final String message;

  const MovementFail(this.message);
}
