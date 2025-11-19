part of 'entry_bloc.dart';

sealed class EntryState extends Equatable {
  const EntryState();

  @override
  List<Object> get props => [];
}

final class EntryInitial extends EntryState {}

final class EntryLoad extends EntryState {}

final class EntryProcess extends EntryState {}

final class EntryFail extends EntryState {
  final String message;

  const EntryFail(this.message);
}

final class EntrySuccess extends EntryState {}

final class EntryProvideData extends EntryState {
  final List<Entry> entries;

  const EntryProvideData(this.entries);
}

final class EntryProvideProduct extends EntryState {
  final Product product;

  const EntryProvideProduct(this.product);
}

final class EntryRefresh extends EntryState {}
