part of 'closure_bloc.dart';

sealed class ClosureState extends Equatable {
  const ClosureState();

  @override
  List<Object?> get props => [];
}

class ClosureInitial extends ClosureState {
  const ClosureInitial();
}

class ClosureLoading extends ClosureState {
  const ClosureLoading();
}

class ClosureReady extends ClosureState {
  const ClosureReady(this.register);

  final CurrentRegister register;

  @override
  List<Object?> get props => [register];
}

class ClosureSubmitting extends ClosureState {
  const ClosureSubmitting(this.register);

  final CurrentRegister register;

  @override
  List<Object?> get props => [register];
}

class ClosureDone extends ClosureState {
  const ClosureDone(this.closure);

  final CashierClosure closure;

  @override
  List<Object?> get props => [closure];
}

class ClosureFailure extends ClosureState {
  const ClosureFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
