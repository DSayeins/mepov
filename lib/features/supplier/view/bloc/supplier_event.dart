part of 'supplier_bloc.dart';

sealed class SupplierEvent extends Equatable {
  const SupplierEvent();
  @override
  List<Object?> get props => [];
}

final class SupplierInit extends SupplierEvent {
  const SupplierInit();
}

final class SupplierSearch extends SupplierEvent {
  const SupplierSearch(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

final class SupplierCreate extends SupplierEvent {
  const SupplierCreate(this.supplier);
  final Supplier supplier;
  @override
  List<Object?> get props => [supplier];
}

final class SupplierUpdate extends SupplierEvent {
  const SupplierUpdate(this.supplier);
  final Supplier supplier;
  @override
  List<Object?> get props => [supplier];
}

final class SupplierDelete extends SupplierEvent {
  const SupplierDelete(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}
