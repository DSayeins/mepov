import 'package:mepov/cores/helpers/app_texts.dart';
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

  /// Ventes de la période [from] (inclus) – [to] (exclu), les plus récentes d'abord ; sans borne, toutes.
  /// Lignes, paiements, dépenses et clients sont lus par sous-requête sur la même période : aucune liste
  /// d'identifiants n'est passée en paramètre (plafond de variables de SQLite).
  Future<List<Sale>> getAll({DateTime? from, DateTime? to}) async {
    final where = [if (from != null) 'created_at >= ?', if (to != null) 'created_at < ?'].join(' AND ');
    final args = [?from?.toIso8601String(), ?to?.toIso8601String()];
    final whereClause = where.isEmpty ? '' : 'WHERE $where';

    final saleRows = await _db.rawQuery('SELECT * FROM sales $whereClause ORDER BY created_at DESC', args);
    if (saleRows.isEmpty) return [];

    Future<List<Map<String, Object?>>> linked(String table, String column, String selected) =>
        _db.rawQuery('SELECT * FROM $table WHERE $column IN (SELECT $selected FROM sales $whereClause)', args);

    final itemRows = await linked('sale_items', 'sale_id', 'id');
    final paymentRows = await linked('payments', 'sale_id', 'id');
    final expenseRows = await linked('expenses', 'sale_id', 'id');
    final clientRows = await linked('clients', 'id', 'client_id');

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
        userId: row['user_id'] as String?,
        userName: row['user_name'] as String?,
        discount: row['discount'] as int? ?? 0,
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
        'user_id': sale.userId,
        'user_name': sale.userName,
        'discount': sale.discount,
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
            'reason': AppTexts.refundMovementReason(sale.id),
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
            'reason': AppTexts.saleMovementReason(sale.id),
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
          'category': AppTexts.saleRefundExpenseCategory,
          'created_at': now,
          'sale_id': sale.id,
          'payment_method': (sale.paymentMethod ?? PaymentMethod.cash).toDb(),
        });
      }

      // 4. Paiements : ceux fournis (plusieurs modes, acompte d'un crédit) ; à défaut, une vente comptant
      //    est réglée en une fois dans son mode. Le reste d'un crédit est réglé plus tard.
      if (sale.type != SaleType.refund) {
        final payments = sale.payments ??
            [
              if (sale.type == SaleType.sale && sale.paymentMethod != null)
                Payment(id: '', saleId: sale.id, amount: sale.total, paymentMethod: sale.paymentMethod!, createdAt: sale.createdAt),
            ];
        for (final payment in payments) {
          await txn.insert('payments', {
            'id': const Uuid().v4(),
            'sale_id': sale.id,
            'amount': payment.amount,
            'payment_method': payment.paymentMethod.toDb(),
            'created_at': sale.createdAt.toIso8601String(),
          });
        }
      }
    });
  }
}
