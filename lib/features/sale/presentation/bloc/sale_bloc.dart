import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/sale/domain/usecases/create_sale.dart';
import 'package:mepov/features/sale/domain/usecases/export_sale_product_summary.dart';
import 'package:mepov/features/sale/domain/usecases/export_sales.dart';
import 'package:mepov/features/sale/domain/usecases/get_sale_items.dart';
import 'package:mepov/features/sale/domain/usecases/get_sales_by_shop.dart';
import 'package:mepov/features/sale/domain/usecases/print_sale_ticket.dart';

part 'sale_event.dart';
part 'sale_state.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  SaleBloc({
    required GetSalesByShop getSalesByShop,
    required GetSaleItems getSaleItems,
    required CreateSale createSale,
    required ExportSales exportSales,
    required ExportSaleProductSummary exportSaleProductSummary,
    required PrintSaleTicket printSaleTicket,
    required ActivityLogService activityLogService,
  }) : _getSalesByShop = getSalesByShop,
       _getSaleItems = getSaleItems,
       _createSale = createSale,
       _exportSales = exportSales,
       _exportSaleProductSummary = exportSaleProductSummary,
       _printSaleTicket = printSaleTicket,
       _activityLogService = activityLogService,
       super(SaleInitial()) {
    on<LoadSalesRequested>(_onLoad);
    on<LoadSaleItemsRequested>(_onLoadItems);
    on<CreateSaleRequested>(_onCreate);
    on<ExportSalesRequested>(_onExport);
    on<ExportSaleProductSummaryRequested>(_onExportProductSummary);
    on<PrintSaleTicketRequested>(_onPrintTicket);
  }

  final GetSalesByShop _getSalesByShop;
  final GetSaleItems _getSaleItems;
  final CreateSale _createSale;
  final ExportSales _exportSales;
  final ExportSaleProductSummary _exportSaleProductSummary;
  final PrintSaleTicket _printSaleTicket;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadSalesRequested event, Emitter<SaleState> emit) async {
    emit(SaleLoading());
    final result = await _getSalesByShop(from: event.from, to: event.to);
    result.fold(
      (failure) => emit(SaleFailure(failure.message)),
      (sales) => emit(SaleLoaded(sales)),
    );
  }

  Future<void> _onLoadItems(LoadSaleItemsRequested event, Emitter<SaleState> emit) async {
    emit(SaleItemsLoading());
    final result = await _getSaleItems(event.saleId);
    result.fold(
      (failure) => emit(SaleFailure(failure.message)),
      (items) => emit(SaleItemsLoaded(items)),
    );
  }

  Future<void> _onCreate(CreateSaleRequested event, Emitter<SaleState> emit) async {
    emit(SaleProcessing());
    final result = await _createSale(event.sale);
    final created = result.isRight();
    result.fold(
      (failure) => emit(SaleFailure(failure.message)),
      (_) {
        final sale = event.sale;
        if (sale.type == SaleType.refund) {
          _activityLogService.log(
            ActivityAction.refundCreated,
            details: [AppTexts.saleTicketNumber(sale.id), Convert.numberToDisplay(sale.total), ?sale.paymentMethod?.label]
                .join(' · '),
          );
        } else {
          _activityLogService.log(
            ActivityAction.saleCreated,
            details: [
              AppTexts.saleTicketNumber(sale.id),
              Convert.numberToDisplay(sale.total),
              if (sale.discount > 0) AppTexts.saleGlobalDiscountLog(Convert.numberToDisplay(sale.discount)),
              ..._paymentDetails(sale),
            ].join(' · '),
          );
        }
        emit(SaleCreated(sale.type));
      },
    );
    if (created && event.printTicket) await _printTicket(event.sale, emit);
  }

  /// Règlement d'une vente pour le journal : le mode, chaque mode et son montant s'il y en a plusieurs,
  /// ou la mention du crédit suivie de l'éventuel acompte.
  static List<String> _paymentDetails(Sale sale) {
    final payments = sale.payments ?? const <Payment>[];
    String describe(Payment p) => '${p.paymentMethod.label} ${Convert.numberToDisplay(p.amount)}';
    if (sale.type == SaleType.credit) {
      return [AppTexts.saleCredit, if (payments.isNotEmpty) AppTexts.saleDownPaymentLog(payments.map(describe).join(' + '))];
    }
    if (payments.length > 1) return [payments.map(describe).join(' + ')];
    return [?(payments.firstOrNull?.paymentMethod ?? sale.paymentMethod)?.label];
  }

  Future<void> _onPrintTicket(PrintSaleTicketRequested event, Emitter<SaleState> emit) =>
      _printTicket(event.sale, emit);

  Future<void> _printTicket(Sale sale, Emitter<SaleState> emit) async {
    final result = await _printSaleTicket(sale);
    result.fold((failure) => emit(SaleFailure(failure.message)), (_) {});
  }

  Future<void> _onExport(ExportSalesRequested event, Emitter<SaleState> emit) async {
    emit(SaleExporting());
    final result = await _exportSales(event.sales);
    result.fold(
      (failure) => emit(SaleFailure(failure.message)),
      (path) => emit(SaleExported(path: path)),
    );
  }

  Future<void> _onExportProductSummary(ExportSaleProductSummaryRequested event, Emitter<SaleState> emit) async {
    emit(SaleExporting());
    final result = await _exportSaleProductSummary(event.sales);
    result.fold(
      (failure) => emit(SaleFailure(failure.message)),
      (path) => emit(SaleExported(path: path)),
    );
  }
}
