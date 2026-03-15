part of 'supplier_bloc.dart';

sealed class SupplierState extends Equatable {
  const SupplierState();
  @override
  List<Object?> get props => [];
}

final class SupplierInitial extends SupplierState {}

final class SupplierLoading extends SupplierState {}

final class SupplierProcessing extends SupplierState {}

final class SupplierLoaded extends SupplierState {
  const SupplierLoaded(this.suppliers);
  final List<Supplier> suppliers;
  @override
  List<Object?> get props => [suppliers];
}

final class SupplierCreated extends SupplierState {}

final class SupplierUpdated extends SupplierState {}

final class SupplierDeleted extends SupplierState {}

final class SupplierError extends SupplierState {
  const SupplierError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
