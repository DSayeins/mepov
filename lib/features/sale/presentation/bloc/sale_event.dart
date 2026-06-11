part of 'sale_bloc.dart';

sealed class SaleEvent extends Equatable {
  const SaleEvent();

  @override
  List<Object?> get props => [];
}

final class LoadSalesRequested extends SaleEvent {
  const LoadSalesRequested();
}

final class LoadSaleItemsRequested extends SaleEvent {
  const LoadSaleItemsRequested(this.saleId);

  final String saleId;

  @override
  List<Object?> get props => [saleId];
}

final class CreateSaleRequested extends SaleEvent {
  const CreateSaleRequested(this.sale);

  final Sale sale;

  @override
  List<Object?> get props => [sale];
}

final class ExportSalesRequested extends SaleEvent {
  const ExportSalesRequested(this.sales);

  final List<Sale> sales;

  @override
  List<Object?> get props => [sales];
}

final class ExportSaleProductSummaryRequested extends SaleEvent {
  const ExportSaleProductSummaryRequested(this.sales);

  final List<Sale> sales;

  @override
  List<Object?> get props => [sales];
}
