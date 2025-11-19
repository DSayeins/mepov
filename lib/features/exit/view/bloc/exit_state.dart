part of 'exit_bloc.dart';

sealed class ExitState extends Equatable {
  const ExitState();

  @override
  List<Object> get props => [];
}

final class ExitInitial extends ExitState {}

final class ExitLoad extends ExitState {}

final class ExitProductLoad extends ExitState {}

final class ExitProcess extends ExitState {}

final class ExitFail extends ExitState {
  final String message;

  const ExitFail(this.message);
}

final class ExitSuccess extends ExitState {}

final class ExitProvideData extends ExitState {
  final List<Exit> exits;

  const ExitProvideData(this.exits);
}

final class ExitProvideProduct extends ExitState {
  final Product product;

  const ExitProvideProduct(this.product);
}
