import 'package:flutter/foundation.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/services/pdf_receipt_builder.dart';
import 'package:printing/printing.dart';

// ─────────────────────────────────────────────
//  RECEIPT SERVICE
//  Impression du reçu via la boîte de dialogue
//  système. Toutes les erreurs sont catchées et
//  loggées — ne fait jamais crasher l'appelant.
// ─────────────────────────────────────────────

class ReceiptService {
  /// Ouvre la boîte de dialogue d'impression système.
  /// Retourne [true] si l'impression a été lancée,
  /// [false] en cas d'erreur (absende d'imprimante, etc.).
  static Future<bool> printReceipt({
    required List<CartData> items,
    required int net,
    required String paymentMethod,
    required DateTime date,
    int? received,
    int? change,
    String? cashierName,
  }) async {
    try {
      final bytes = await PdfReceiptBuilder.build(
        items: items,
        net: net,
        paymentMethod: paymentMethod,
        date: date,
        received: received,
        change: change,
        cashierName: cashierName,
      );

      await Printing.layoutPdf(
        onLayout: (_) => bytes,
        name: 'Recu_${_filename(date)}',
      );

      return true;
    } catch (e, st) {
      debugPrint('[ReceiptService] Erreur impression : $e');
      debugPrintStack(stackTrace: st, label: '[ReceiptService]');
      return false;
    }
  }

  static String _filename(DateTime d) {
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${d.year}${pad(d.month)}${pad(d.day)}_${pad(d.hour)}${pad(d.minute)}';
  }
}
