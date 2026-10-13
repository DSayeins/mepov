import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

class SaleLocalDatasource {
  const SaleLocalDatasource(this._db);

  final Database _db;

  Future<List<Sale>> getAll() async {
    final saleRows = await _db.query('sales', orderBy: 'created_at DESC');
    if (saleRows.isEmpty) return [];

    final saleIds = saleRows.map((r) => r['id'] as String).toList();
    final clientIds = saleRows.map((r) => r['client_id'] as String?).whereType<String>().toSet().toList();

    String ph(List<String> ids) => ids.map((_) => '?').join(', ');

    final itemRows = await _db.rawQuery('SELECT * FROM sale_items WHERE sale_id IN (${ph(saleIds)})', saleIds);
    final paymentRows = await _db.rawQuery('SELECT * FROM payments WHERE sale_id IN (${ph(saleIds)})', saleIds);
    final expenseRows = await _db.rawQuery('SELECT * FROM expenses WHERE sale_id IN (${ph(saleIds)})', saleIds);
    final clientRows = clientIds.isEmpty
        ? <Map<String, Object?>>[]
        : await _db.rawQuery('SELECT * FROM clients WHERE id IN (${ph(clientIds)})', clientIds);

    final itemsBySale = <String, List<SaleItem>>{};
    for (final row in itemRows) {
      final sid = row['sale_id'] as String;
      itemsBySale.putIfAbsent(sid, () => []).add(SaleItem.fromMap(row));
    }

    final paymentsBySale = <String, List<Payment>>{};
    for (final row in paymentRows) {
      final sid = row['sale_id'] as String;
      paymentsBySale.putIfAbsent(sid, () => []).add(Payment.fromMap(row));
    }

    final expensesBySale = <String, List<Expense>>{};
    for (final row in expenseRows) {
      final sid = row['sale_id'] as String;
      expensesBySale.putIfAbsent(sid, () => []).add(Expense.fromMap(row));
    }

    final clientById = <String, Client>{for (final row in clientRows) row['id'] as String: Client.fromMap(row)};

    return saleRows.map((row) {
      final sid = row['id'] as String;
      final cid = row['client_id'] as String?;
      return Sale(
        id: sid,
        type: SaleType.fromDb(row['type'] as String),
        status: SaleStatus.fromDb(row['status'] as String),
        total: row['total'] as int,
        createdAt: DateTime.parse(row['created_at'] as String),
        paymentMethod: row['payment_method'] != null ? PaymentMethod.fromDb(row['payment_method'] as String) : null,
        clientId: cid,
        client: cid != null ? clientById[cid] : null,
        items: itemsBySale[sid] ?? [],
        payments: paymentsBySale[sid] ?? [],
        expenses: expensesBySale[sid] ?? [],
      );
    }).toList();
  }

  Future<List<SaleItem>> getItems(String saleId) async {
    final rows = await _db.query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
    return rows.map(SaleItem.fromMap).toList();
  }

  Future<void> create(Sale sale) async {
    await _db.transaction((txn) async {
      // 1. Insérer la vente
      await txn.insert('sales', {
        'id': sale.id,
        'type': sale.type.toDb(),
        'status': sale.status.toDb(),
        'total': sale.total,
        if (sale.paymentMethod != null) 'payment_method': sale.paymentMethod!.toDb(),
        if (sale.clientId != null) 'client_id': sale.clientId,
        'created_at': sale.createdAt.toIso8601String(),
      });

      // 2. Insérer les lignes, décrémenter le stock et enregistrer le mouvement
      final now = sale.createdAt.toIso8601String();

      for (final item in sale.items ?? []) {
        final itemId = const Uuid().v4();
        final movementId = const Uuid().v4();

        await txn.insert('sale_items', {
          'id': itemId,
          'sale_id': sale.id,
          'product_id': item.productId,
          'product_name': item.productName,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'reduction': item.reduction,
        });

        if (sale.type == SaleType.refund) {
          await txn.rawUpdate('UPDATE products SET quantity = quantity + ? WHERE id = ?', [
            item.quantity,
            item.productId,
          ]);
          await txn.insert('movements', {
            'id': movementId,
            'product_id': item.productId,
            'type': 'stock_in',
            'quantity': item.quantity,
            'origin': null,
            'destination': null,
            'reason': 'remboursement #${sale.id}',
            'created_at': now,
            'source': MovementSource.refund.toDb(),
          });
        } else {
          await txn.rawUpdate('UPDATE products SET quantity = quantity - ? WHERE id = ?', [
            item.quantity,
            item.productId,
          ]);
          await txn.insert('movements', {
            'id': movementId,
            'product_id': item.productId,
            'type': 'stock_out',
            'quantity': item.quantity,
            'origin': null,
            'destination': null,
            'reason': 'vente #${sale.id}',
            'created_at': now,
            'source': MovementSource.sale.toDb(),
          });
        }
      }

      // 3. Remboursement → créer une dépense (impact caisse)
      if (sale.type == SaleType.refund) {
        await txn.insert('expenses', {
          'id': const Uuid().v4(),
          'amount': sale.total,
          'category': 'Remboursement',
          'created_at': now,
          'sale_id': sale.id,
          'payment_method': (sale.paymentMethod ?? PaymentMethod.cash).toDb(),
        });
      }

      // 4. Vente comptant → créer le paiement immédiatement
      //    Vente à crédit → le paiement sera créé lors du règlement
      if (sale.type == SaleType.sale && sale.paymentMethod != null) {
        final paymentId = const Uuid().v4();
        await txn.insert('payments', {
          'id': paymentId,
          'sale_id': sale.id,
          'amount': sale.total,
          'payment_method': sale.paymentMethod!.toDb(),
          'created_at': sale.createdAt.toIso8601String(),
        });
      }
    });
  }
}
