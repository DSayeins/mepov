import 'dart:convert';

import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

class TransferLocalDatasource {
  const TransferLocalDatasource(this._db);

  final Database _db;

  // ── Envois ────────────────────────────────────────────────────────────

  Future<void> insertSent(Transfer transfer) async {
    await _db.insert(
      'transfers_sent',
      transfer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Transfer>> getSentHistory() async {
    final rows = await _db.query('transfers_sent', orderBy: 'created_at DESC');
    return rows.map(Transfer.fromMap).toList();
  }

  // ── Réceptions ───────────────────────────────────────────────────────

  Future<void> insertReceived(Transfer transfer) async {
    await _db.insert(
      'transfers_received',
      transfer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Transfer>> getReceivedHistory() async {
    final rows = await _db.query('transfers_received', orderBy: 'created_at DESC');
    return rows.map(Transfer.fromMap).toList();
  }

  Future<bool> isAcknowledged(String id) async {
    final rows = await _db.query(
      'transfers_received',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // ── Boutiques de destination (cache de GET /api/shops) ────────────────

  /// Remplace le cache par la liste du serveur.
  Future<void> saveDestinations(List<Shop> shops) async {
    await _db.transaction((txn) async {
      await txn.delete('shop_destinations');
      for (final shop in shops) {
        await txn.insert('shop_destinations', {'id': shop.id, 'name': shop.name});
      }
    });
  }

  Future<List<Shop>> getDestinations() async {
    final rows = await _db.query('shop_destinations', orderBy: 'name ASC');
    return rows.map(Shop.fromMap).toList();
  }

  // ── Stock ─────────────────────────────────────────────────────────────

  Future<String> findOrCreateProductId(String name) async {
    final rows = await _db.query(
      'products',
      // Un produit supprimé n'est pas réutilisé : un transfert reçu en crée un nouveau.
      where: 'LOWER(name) = ? AND deleted_at IS NULL',
      whereArgs: [name.toLowerCase()],
      limit: 1,
    );
    if (rows.isNotEmpty) return rows.first['id'] as String;
    final id = const Uuid().v4();
    await _db.insert('products', {
      'id': id,
      'name': name,
      'price': 0,
      'quantity': 0,
      'alert_threshold': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
    return id;
  }

  Future<void> createStockMovement(String productName, int quantity, String fromShop) async {
    final productId = await findOrCreateProductId(productName);
    await _db.transaction((txn) async {
      await txn.insert('movements', {
        'id': const Uuid().v4(),
        'product_id': productId,
        'type': 'stock_in',
        'quantity': quantity,
        'origin': fromShop,
        'destination': null,
        'reason': null,
        'created_at': DateTime.now().toIso8601String(),
        'source': MovementSource.transfer.toDb(),
      });
      await txn.rawUpdate(
        'UPDATE products SET quantity = quantity + ? WHERE id = ?',
        [quantity, productId],
      );
    });
  }

  Future<void> decrementStock(String productName, int quantity, String toShop) async {
    final productId = await findOrCreateProductId(productName);
    await _db.transaction((txn) async {
      await txn.insert('movements', {
        'id': const Uuid().v4(),
        'product_id': productId,
        'type': 'stock_out',
        'quantity': quantity,
        'origin': null,
        'destination': toShop,
        'reason': null,
        'created_at': DateTime.now().toIso8601String(),
        'source': MovementSource.transfer.toDb(),
      });
      // Pas de borne à 0 : la marchandise est déjà partie (transfert envoyé). Un stock négatif garde
      // le stock cohérent avec l'historique et signale l'écart, à corriger par un ajustement.
      await txn.rawUpdate(
        'UPDATE products SET quantity = quantity - ? WHERE id = ?',
        [quantity, productId],
      );
    });
  }

  // ── File d'attente offline ────────────────────────────────────────────

  Future<void> enqueue(String action, Map<String, dynamic> payload) async {
    await _db.insert('transfer_queue', {
      'id': const Uuid().v4(),
      'action': action,
      'payload': jsonEncode(payload),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getQueue() async {
    final rows = await _db.query('transfer_queue', orderBy: 'created_at ASC');
    return rows
        .map((r) => {
              'id': r['id'],
              'action': r['action'],
              'payload': jsonDecode(r['payload'] as String) as Map<String, dynamic>,
            })
        .toList();
  }

  Future<void> dequeue(String id) async {
    await _db.delete('transfer_queue', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> hasQueuedItems() async {
    final rows = await _db.query('transfer_queue', limit: 1);
    return rows.isNotEmpty;
  }
}
