import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Ticket Z au format 80 mm, construit uniquement depuis l'instantané de la clôture.
class TicketZService {
  const TicketZService();

  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  Future<void> print(CashierClosure closure) async {
    final bytes = await build(closure);
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: AppTexts.ticketZName(closure.number));
  }

  Future<Uint8List> build(CashierClosure c) async {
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

    String amount(int value) => '${Convert.numberToDisplay(value)} ${AppTexts.currency}';
    String signed(int value) => '${Convert.signedNumberToDisplay(value)} ${AppTexts.currency}';

    final doc = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80.copyWith(marginLeft: 8, marginRight: 8, marginTop: 10, marginBottom: 10),
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                AppTexts.ticketZTitle,
                style: pw.TextStyle(font: bold, fontSize: 11),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(AppTexts.ticketZNumber(c.number), style: strong, textAlign: pw.TextAlign.center),
              pw.SizedBox(height: 4),
              pw.Text(
                c.shopName,
                style: pw.TextStyle(font: bold, fontSize: 12),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 4),
              pw.Text(AppTexts.ticketZPeriod, style: small),
              line(AppTexts.ticketZFrom, _dateFmt.format(c.periodStart), style: small),
              line(AppTexts.ticketZTo, _dateFmt.format(c.periodEnd), style: small),
              pw.Divider(thickness: 0.5),
              pw.Text(AppTexts.ticketZPayments, style: strong),
              pw.SizedBox(height: 2),
              for (final entry in c.paymentsByMethod.entries) line(entry.key.label, amount(entry.value)),
              line(AppTexts.ticketZPaymentsTotal, amount(c.payment), style: strong),
              pw.Divider(thickness: 0.5),
              line(AppTexts.ticketZExpenses, '-${amount(c.expense)}'),
              line('  ${AppTexts.ticketZCashPart}', '-${amount(c.cashExpense)}', style: small),
              line(AppTexts.ticketZRefunds, '-${amount(c.refund)}'),
              line('  ${AppTexts.ticketZCashPart}', '-${amount(c.cashRefund)}', style: small),
              pw.SizedBox(height: 3),
              line(AppTexts.ticketZNet.toUpperCase(), amount(c.net), style: pw.TextStyle(font: bold, fontSize: 11)),
              pw.Divider(thickness: 0.5),
              line(AppTexts.ticketZExpected, amount(c.expected)),
              line(AppTexts.ticketZCounted, amount(c.counted)),
              line(AppTexts.ticketZGap, signed(c.gap), style: strong),
              if (c.reason case final reason?) line(AppTexts.ticketZReason, reason.label),
              if (c.comment case final comment? when comment.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text('${AppTexts.ticketZComment} : $comment', style: small),
              ],
              pw.Divider(thickness: 0.5),
              line(AppTexts.ticketZSalesCount, '${c.salesCount}'),
              line(AppTexts.ticketZExpensesCount, '${c.expensesCount}'),
              pw.SizedBox(height: 8),
              pw.Text(AppTexts.ticketZClosedBy(c.userName), style: small, textAlign: pw.TextAlign.center),
              pw.Text(_dateFmt.format(c.createdAt), style: small, textAlign: pw.TextAlign.center),
            ],
          ),
        ),
      );
    return doc.save();
  }
}
