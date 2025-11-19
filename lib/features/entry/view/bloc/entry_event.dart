part of 'entry_bloc.dart';

sealed class EntryEvent extends Equatable {
  const EntryEvent();

  @override
  List<Object> get props => [];
}

final class EntryInit extends EntryEvent {
  final int productId;

  const EntryInit(this.productId);
}

final class EntryDelete extends EntryEvent {
  final int id;

  const EntryDelete(this.id);
}

final class EntryStore extends EntryEvent {
  final Map<String, dynamic> data;

  const EntryStore(this.data);
}

final class EntryRefreshProduct extends EntryEvent {
  final int productId;

  const EntryRefreshProduct(this.productId);
}
