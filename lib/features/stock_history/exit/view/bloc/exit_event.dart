part of 'exit_bloc.dart';

sealed class ExitEvent extends Equatable {
  const ExitEvent();

  @override
  List<Object> get props => [];
}

final class ExitInit extends ExitEvent {
  final int stockId;

  const ExitInit(this.stockId);
}

final class ExitDelete extends ExitEvent {
  final int id;

  const ExitDelete(this.id);
}
