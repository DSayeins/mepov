import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';

class SaleExportService {
  const SaleExportService();

  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  Future<String> exportToExcel(List<Sale> sales) async {
    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.saleDate,
      AppTexts.saleType,
      AppTexts.saleStatus,
      '${AppTexts.saleGlobalDiscount} (${AppTexts.currency})',
      '${AppTexts.saleTotal} (${AppTexts.currency})',
      '${AppTexts.creditPaid} (${AppTexts.currency})',
      '${AppTexts.creditRemain} (${AppTexts.currency})',
      AppTexts.salePaymentMethod,
      AppTexts.saleClient,
      AppTexts.saleExportClientPhone,
      AppTexts.saleUser,
      AppTexts.saleItemProduct,
      AppTexts.saleItemQty,
      '${AppTexts.saleItemUnitPrice} (${AppTexts.currency})',
      '${AppTexts.saleDiscount} (${AppTexts.currency})',
      '${AppTexts.saleItemSubtotal} (${AppTexts.currency})',
      '${AppTexts.saleRefund} (${AppTexts.currency})',
    ]);

    for (final s in sales) {
      final typeLabel = _typeLabel(s.type);
      final statusLabel = _statusLabel(s.status);
      final methods = s.payments?.map((p) => _methodLabel(p.paymentMethod)).toSet().join(', ') ?? '';
      final refundAmount = s.expenses != null && s.expenses!.isNotEmpty
          ? s.expenses!.fold<int>(0, (sum, e) => sum + e.amount)
          : '';

      final items = s.items ?? [];
      if (items.isEmpty) {
        builder.addRow([
          _dateFmt.format(s.createdAt),
          typeLabel,
          statusLabel,
          s.discount,
          s.total,
          s.paidAmount,
          s.remainingAmount,
          methods,
          s.client?.name ?? '',
          s.client?.phone ?? '',
          s.userName ?? '',
          '',
          '',
          '',
          '',
          '',
          refundAmount,
        ]);
      } else {
        for (int i = 0; i < items.length; i++) {
          final item = items[i];
          builder.addRow([
            i == 0 ? _dateFmt.format(s.createdAt) : '',
            i == 0 ? typeLabel : '',
            i == 0 ? statusLabel : '',
            i == 0 ? s.discount : '',
            i == 0 ? s.total : '',
            i == 0 ? s.paidAmount : '',
            i == 0 ? s.remainingAmount : '',
            i == 0 ? methods : '',
            i == 0 ? (s.client?.name ?? '') : '',
            i == 0 ? (s.client?.phone ?? '') : '',
            i == 0 ? (s.userName ?? '') : '',
            item.productName,
            item.quantity,
            item.unitPrice,
            item.reduction,
            item.subtotal,
            i == 0 ? refundAmount : '',
          ]);
        }
      }
    }

    return builder.build().export(
      filename: 'ventes_${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
      sheetName: AppTexts.saleHistory,
    );
  }

  /// Agrège les articles de [sales] par produit et exporte le récapitulatif.
  Future<String> exportProductSummary(List<Sale> sales) async {
    // Agrégation : productName → {qty, total}
    final Map<String, ({int qty, int total})> agg = {};
    for (final s in sales.where((s) => s.type != SaleType.refund)) {
      for (final item in s.items ?? []) {
        final prev = agg[item.productName];
        agg[item.productName] = prev == null
            ? (qty: item.quantity, total: item.subtotal)
            : (qty: prev.qty + item.quantity as int, total: prev.total + item.subtotal as int);
      }
    }

    final sorted = agg.entries.toList()..sort((a, b) => b.value.total.compareTo(a.value.total));

    final builder = ExcelDataBuilder().withHeaders([
      AppTexts.saleItemProduct,
      AppTexts.saleTotalQty,
      '${AppTexts.saleTotal} (${AppTexts.currency})',
    ]);

    for (final entry in sorted) {
      builder.addRow([entry.key, entry.value.qty, entry.value.total]);
    }

    return builder.build().export(
      filename: 'ventes_produits_${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
      sheetName: AppTexts.saleExportProducts,
    );
  }

  static String _typeLabel(SaleType t) => switch (t) {
    SaleType.sale => AppTexts.saleCaisse,
    SaleType.credit => AppTexts.saleCredit,
    SaleType.refund => AppTexts.saleRefund,
  };

  static String _statusLabel(SaleStatus s) => switch (s) {
    SaleStatus.completed => AppTexts.saleCompleted,
    SaleStatus.deferred => AppTexts.saleDeferred,
  };

  static String _methodLabel(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => AppTexts.saleCash,
    PaymentMethod.card => AppTexts.saleCard,
    PaymentMethod.nita => AppTexts.saleNita,
    PaymentMethod.amana => AppTexts.saleAmana,
    PaymentMethod.wave => AppTexts.saleWave,
  };
}
