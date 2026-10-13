import 'package:mepov/cores/models/client.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ClientLocalDatasource {
  const ClientLocalDatasource(this._db);

  final Database _db;

  Future<List<Client>> getAll() async {
    await _db.rawDelete('DELETE FROM clients WHERE id IS NULL');
    final rows = await _db.rawQuery(
      'SELECT * FROM clients WHERE id IS NOT NULL AND deleted_at IS NULL ORDER BY name ASC',
    );
    return rows.map(Client.fromMap).toList();
  }

  Future<void> create(Client client) async {
    await _db.insert('clients', {'id': client.id, ...client.toMap()});
  }

  Future<void> update(Client client) async {
    await _db.update('clients', client.toMap(), where: 'id = ?', whereArgs: [client.id]);
  }

  Future<bool> hasCredits(String id) async {
    final rows = await _db.rawQuery(
      "SELECT 1 FROM sales WHERE client_id = ? AND type = 'credit' LIMIT 1",
      [id],
    );
    return rows.isNotEmpty;
  }

  Future<void> delete(String id) async {
    // Suppression logique : la ligne reste, pour être synchronisée avec son `deleted_at`, et le nom
    // reste affiché dans l'historique des ventes et des crédits.
    await _db.update(
      'clients',
      {'deleted_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
