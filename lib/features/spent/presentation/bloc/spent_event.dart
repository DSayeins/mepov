part of 'spent_bloc.dart';

@immutable
sealed class SpentEvent {}

final class SpentGetAllEvent extends SpentEvent {}

final class SpentAddEvent extends SpentEvent {
  final Expense spent;

  SpentAddEvent(this.spent);
}

final class SpentDeleteEvent extends SpentEvent {
  final int id;

  SpentDeleteEvent(this.id);
}

final class SpentExportEvent extends SpentEvent {}

final class SpentGetAllByCasherEvent extends SpentEvent {
  final int id;

  SpentGetAllByCasherEvent(this.id);
}

final class SpentSearchEvent extends SpentEvent {
  final String value;

  SpentSearchEvent(this.value);
}
