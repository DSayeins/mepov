part of 'bring_back_bloc.dart';

@immutable
sealed class BringBackEvent {}

final class BringBackDisplayListEvent extends BringBackEvent {}

final class BringBackInitAddForm extends BringBackEvent {}

final class BringBackAddItemEvent extends BringBackEvent {
  final BringBack bringBack;

  BringBackAddItemEvent(this.bringBack);
}

final class BringBackSearchEvent extends BringBackEvent {
  final String value;
  final bool isDescription;

  BringBackSearchEvent({
    this.value = '',
    this.isDescription = false,
  });
}
