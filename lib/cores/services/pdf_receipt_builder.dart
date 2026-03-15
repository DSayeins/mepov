import 'dart:typed_data';

import 'package:mepov/cores/models/cart_data.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ─────────────────────────────────────────────
//  PDF RECEIPT BUILDER
//  Construction pure du document PDF.
//  Aucun effet de bord (pas d'impression, pas
//  de sauvegarde) : renvoie des bytes.
// ─────────────────────────────────────────────

class PdfReceiptBuilder {
  // Format ticket thermique 80 mm
  static const _pageWidth = 227.0; // ≈ 80 mm en points

  static const _shopName = 'Mepov';
  static const _shopSubtitle = 'Point de vente';

  // ─────────────────────────────────────────────
  //  POINT D'ENTRÉE
  // ─────────────────────────────────────────────

  /// Construit le PDF et retourne les bytes bruts.
  static Future<Uint8List> build({
    required List<CartData> items,
    required int net,
    required String paymentMethod,
    required DateTime date,
    int? received,
    int? change,
    String? cashierName,
  }) async {
    final brut = items.fold(0, (s, i) => s + i.price * i.quantity);
    final totalDiscount = items.fold(0, (s, i) => s + i.discount);

    // Hauteur estimée : évite les problèmes de double.infinity sur desktop
    final estimatedHeight = _estimateHeight(
      items,
      hasDiscount: totalDiscount > 0,
      hasReceived: received != null,
      cashierName: cashierName,
    );

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          _pageWidth,
          estimatedHeight,
          marginTop: 10,
          marginBottom: 10,
          marginLeft: 10,
          marginRight: 10,
        ),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildHeader(date),
            _divider(),
            _buildItemsTable(items),
            _divider(),
            _buildTotals(brut: brut, discount: totalDiscount, net: net),
            _divider(),
            _buildPayment(paymentMethod: paymentMethod, received: received, change: change),
            _divider(),
            if (cashierName != null) ...[
              _buildCashier(cashierName),
              _divider(),
            ],
            _buildFooter(),
          ],
        ),
      ),
    );

    return doc.save();
  }

  // ─────────────────────────────────────────────
  //  ESTIMATION DE HAUTEUR
  // ─────────────────────────────────────────────

  static double _estimateHeight(
    List<CartData> items, {
    required bool hasDiscount,
    required bool hasReceived,
    String? cashierName,
  }) {
    // Section header
    double h = 80;
    // Séparateurs
    h += cashierName != null ? 6 * 20 : 5 * 20;
    // Table items : en-tête (20pt) + lignes (16pt chacune, +10 si remise)
    h += 20;
    for (final item in items) {
      h += 20;
      if (item.discount > 0) h += 12;
    }
    // Totaux
    h += hasDiscount ? 60 : 30;
    // Paiement
    h += hasReceived ? 55 : 25;
    // Caissier + footer
    h += 50;
    // Marges
    h += 20;
    return h;
  }

  // ─────────────────────────────────────────────
  //  SECTIONS
  // ─────────────────────────────────────────────

  static pw.Widget _buildHeader(DateTime date) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          _shopName,
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          _shopSubtitle,
          style: const pw.TextStyle(fontSize: 10),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          _formatDate(date),
          style: const pw.TextStyle(fontSize: 9),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }

  static pw.Widget _buildItemsTable(List<CartData> items) {
    return pw.Column(
      children: [
        pw.Row(
          children: [
            pw.Expanded(
              flex: 4,
              child: pw.Text('Article', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(
              width: 28,
              child: pw.Text(
                'Qté',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.SizedBox(
              width: 48,
              child: pw.Text(
                'P.U',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.SizedBox(
              width: 52,
              child: pw.Text(
                'Total',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        ...items.map(_buildItemRow),
      ],
    );
  }

  static pw.Widget _buildItemRow(CartData item) {
    final total = item.price * item.quantity - item.discount;
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                flex: 4,
                child: pw.Text(item.name, style: const pw.TextStyle(fontSize: 9)),
              ),
              pw.SizedBox(
                width: 28,
                child: pw.Text('×${item.quantity}', style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.center),
              ),
              pw.SizedBox(
                width: 48,
                child: pw.Text(_fmt(item.price), style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.right),
              ),
              pw.SizedBox(
                width: 52,
                child: pw.Text(
                  _fmt(total),
                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
          if (item.discount > 0)
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 8),
              child: pw.Text('Remise: -${_fmt(item.discount)}', style: const pw.TextStyle(fontSize: 8)),
            ),
        ],
      ),
    );
  }

  static pw.Widget _buildTotals({required int brut, required int discount, required int net}) {
    return pw.Column(
      children: [
        if (discount > 0) ...[
          _row('Sous-total', _fmt(brut)),
          _row('Remise', '-${_fmt(discount)}'),
        ],
        _row('TOTAL', _fmt(net), bold: true, large: true),
      ],
    );
  }

  static pw.Widget _buildPayment({
    required String paymentMethod,
    int? received,
    int? change,
  }) {
    return pw.Column(
      children: [
        _row('Mode de paiement', paymentMethod.toUpperCase()),
        if (received != null) _row('Reçu', _fmt(received)),
        if (change != null && change >= 0) _row('Rendu', _fmt(change), bold: true),
      ],
    );
  }

  static pw.Widget _buildCashier(String name) {
    return pw.Text('Caissier : $name', style: const pw.TextStyle(fontSize: 8), textAlign: pw.TextAlign.center);
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.SizedBox(height: 6),
        pw.Text(
          'Merci pour votre achat !',
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 2),
        pw.Text('À bientôt', style: const pw.TextStyle(fontSize: 8), textAlign: pw.TextAlign.center),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────

  static pw.Widget _divider() => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 5),
        child: pw.Divider(thickness: 0.5),
      );

  static pw.Widget _row(String label, String value, {bool bold = false, bool large = false}) {
    final style = pw.TextStyle(
      fontSize: large ? 11 : 9,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  static String _fmt(int amount) => '$amount Ar';

  static String _formatDate(DateTime d) {
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${pad(d.day)}/${pad(d.month)}/${d.year}  ${pad(d.hour)}:${pad(d.minute)}';
  }
}

