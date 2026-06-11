import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class CreditLocalDatasource {
  const CreditLocalDatasource(this._db);

  final Database _db;

  /// Retourne les clients ayant au moins une vente à crédit non soldée,
  /// avec leurs ventes différées attachées.
  Future<List<Client>> getAll() async {
    final salesRows = await _db.query(
      'sales',
      where: 'type = ? AND status = ?',
      whereArgs: ['credit', 'deferred'],
      orderBy: 'created_at DESC',
    );

    if (salesRows.isEmpty) return [];

    final salesByClient = <String, List<Sale>>{};
    for (final row in salesRows) {
      final clientId = row['client_id'] as String?;
      if (clientId == null) continue;
      salesByClient.putIfAbsent(clientId, () => []).add(Sale.fromMap(row));
    }

    final clients = <Client>[];
    for (final entry in salesByClient.entries) {
      final rows = await _db.query('clients', where: 'id = ?', whereArgs: [entry.key], limit: 1);
      if (rows.isEmpty) continue;
      clients.add(Client.fromMap(rows.first).copyWith(sales: entry.value));
    }

    clients.sort((a, b) => a.name.compareTo(b.name));
    return clients;
  }
}
