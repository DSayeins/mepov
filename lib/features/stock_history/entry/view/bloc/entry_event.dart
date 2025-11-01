part of 'entry_bloc.dart';

sealed class EntryEvent extends Equatable {
  const EntryEvent();

  @override
  List<Object> get props => [];
}

final class EntryInit extends EntryEvent {
  final int stockId;

  const EntryInit(this.stockId);
}

final class EntryDelete extends EntryEvent {
  final int id;

  const EntryDelete(this.id);
}
