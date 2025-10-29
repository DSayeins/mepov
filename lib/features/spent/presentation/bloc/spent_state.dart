part of 'spent_bloc.dart';

@immutable
sealed class SpentState extends Equatable {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

final class SpentInitial extends SpentState {}

final class SpentDisplayList extends SpentState {
  final List<Expense> spends;

  SpentDisplayList(this.spends);
}

final class SpentLoaded extends SpentState {}

final class SpentCatchException extends SpentState {
  final String message;

  SpentCatchException(this.message);
}

final class SpentSearchState extends SpentState {
  final List<Expense> spends;

  SpentSearchState(this.spends);

  @override
  List<Object?> get props => [spends];
}
