part of 'refund_bloc.dart';

sealed class RefundEvent {}

final class RefundGetList extends RefundEvent {}

final class RefundInitAddForm extends RefundEvent {}

final class RefundStore extends RefundEvent {
  final Map<String, dynamic> data;

  RefundStore(this.data);
}

final class RefundSearchEvent extends RefundEvent {
  final String value;
  final bool isDescription;

  RefundSearchEvent({
    this.value = '',
    this.isDescription = false,
  });
}
