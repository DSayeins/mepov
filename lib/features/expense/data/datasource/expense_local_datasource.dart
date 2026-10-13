import 'package:mepov/cores/models/expense.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ExpenseLocalDatasource {
  const ExpenseLocalDatasource(this._db);

  final Database _db;

  Future<List<Expense>> getAll() async {
    final rows = await _db.query('expenses', where: 'deleted_at IS NULL', orderBy: 'created_at DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> create(Expense expense) async {
    await _db.insert('expenses', {...expense.toMap(), 'id': expense.id});
  }

  Future<void> update(Expense expense) async {
    await _db.update('expenses', expense.toMap(), where: 'id = ?', whereArgs: [expense.id]);
  }

  Future<void> delete(String id) async {
    // Suppression logique : la ligne reste, pour être synchronisée avec son `deleted_at`.
    await _db.update(
      'expenses',
      {'deleted_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
