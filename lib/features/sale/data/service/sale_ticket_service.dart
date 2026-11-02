import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Ticket de vente au format 80 mm, imprimé via la fenêtre d'impression du système.
class SaleTicketService {
  const SaleTicketService(this._shopService);

  final ShopService _shopService;

  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  Future<void> print(Sale sale) async {
    final bytes = await build(sale);
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: AppTexts.saleTicketNumber(sale.id));
  }

  Future<Uint8List> build(Sale sale) async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Sora-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Sora-Bold.ttf'));
    final small = pw.TextStyle(font: regular, fontSize: 8);
    final body = pw.TextStyle(font: regular, fontSize: 9);
    final strong = pw.TextStyle(font: bold, fontSize: 9);

    pw.Widget line(String left, String right, {pw.TextStyle? style}) => pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: pw.Text(left, style: style ?? body)),
        pw.SizedBox(width: 6),
        pw.Text(right, style: style ?? body),
      ],
    );

    final items = sale.items ?? [];
    final payments = sale.payments ?? [];
    final doc = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80.copyWith(marginLeft: 8, marginRight: 8, marginTop: 10, marginBottom: 10),
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                _shopService.shopName ?? AppTexts.appName,
                style: pw.TextStyle(font: bold, fontSize: 12),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 4),
              pw.Text(_typeLabel(sale.type).toUpperCase(), style: strong, textAlign: pw.TextAlign.center),
              pw.Text(AppTexts.saleTicketNumber(sale.id), style: small, textAlign: pw.TextAlign.center),
              pw.Text(_dateFmt.format(sale.createdAt), style: small, textAlign: pw.TextAlign.center),
              pw.Divider(thickness: 0.5),
              for (final item in items) ...[
                pw.Text(item.productName, style: body),
                line(
                  '${item.quantity} x ${Convert.numberToDisplay(item.unitPrice)}',
                  Convert.numberToDisplay(item.quantity * item.unitPrice),
                ),
                if (item.reduction > 0)
                  line(AppTexts.saleTicketReduction, '-${Convert.numberToDisplay(item.reduction)}', style: small),
                pw.SizedBox(height: 3),
              ],
              pw.Divider(thickness: 0.5),
              if (sale.discount > 0) ...[
                line(AppTexts.saleSubtotal, Convert.numberToDisplay(sale.subtotal)),
                line(AppTexts.saleGlobalDiscount, '-${Convert.numberToDisplay(sale.discount)}'),
              ],
              line(
                AppTexts.saleTotal.toUpperCase(),
                '${Convert.numberToDisplay(sale.total)} ${AppTexts.currency}',
                style: pw.TextStyle(font: bold, fontSize: 11),
              ),
              pw.SizedBox(height: 4),
              // Un paiement par mode (plusieurs modes, acompte) ; sinon le mode de la vente.
              for (final payment in payments) line(payment.paymentMethod.label, Convert.numberToDisplay(payment.amount)),
              if (payments.isEmpty)
                if (sale.paymentMethod case final method?) line(AppTexts.salePaymentMethod, method.label),
              if (sale.type == SaleType.credit)
                line(AppTexts.saleRemainingDue, Convert.numberToDisplay(sale.remainingAmount), style: strong),
              if (sale.client case final client?) line(AppTexts.saleClient, client.name),
              pw.SizedBox(height: 10),
              pw.Text(AppTexts.saleTicketThanks, style: small, textAlign: pw.TextAlign.center),
            ],
          ),
        ),
      );
    return doc.save();
  }

  static String _typeLabel(SaleType t) => switch (t) {
    SaleType.sale => AppTexts.saleTicketSale,
    SaleType.credit => AppTexts.saleCredit,
    SaleType.refund => AppTexts.saleRefund,
  };
}
