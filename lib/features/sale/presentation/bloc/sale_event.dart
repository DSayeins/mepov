part of 'sale_bloc.dart';

sealed class SaleEvent extends Equatable {
  const SaleEvent();

  @override
  List<Object?> get props => [];
}

/// Charge les ventes de la période [from] (inclus) – [to] (exclu) ; sans borne, tout l'historique.
final class LoadSalesRequested extends SaleEvent {
  const LoadSalesRequested({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}

final class LoadSaleItemsRequested extends SaleEvent {
  const LoadSaleItemsRequested(this.saleId);

  final String saleId;

  @override
  List<Object?> get props => [saleId];
}

final class CreateSaleRequested extends SaleEvent {
  const CreateSaleRequested(this.sale, {this.printTicket = false});

  final Sale sale;

  /// Imprime le ticket une fois la vente enregistrée.
  final bool printTicket;

  @override
  List<Object?> get props => [sale, printTicket];
}

final class PrintSaleTicketRequested extends SaleEvent {
  const PrintSaleTicketRequested(this.sale);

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
